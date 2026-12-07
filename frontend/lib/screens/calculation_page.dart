import "package:flutter/material.dart";

// core
import "../core/AppTheme.dart";
import "../core/UserSession.dart";

// components
import "../components/rowButtons.dart";
import "../components/addItemForm.dart";
import "../components/inputField.dart";
import "../components/statusSnackBar.dart";

class CalculationScreen extends StatefulWidget {
  const CalculationScreen({super.key});

  @override
  State<CalculationScreen> createState() => _CalculationScreen();
}

class _CalculationScreen extends State<CalculationScreen> {
  final _name = TextEditingController();
  final _watt = TextEditingController();
  final _quantity = TextEditingController(text: "1");

  double _hours = 8;
  int _period = 2; // 0 Daily, 1 Weekly, 2 Monthly, 3 Yearly
  bool _loading = true;

  final List<String> labels = ["Daily", "Weekly", "Monthly", "Yearly"];

  final List<String> periodText = [
    "per day",
    "per week",
    "per month",
    "per year",
  ];

  final List<int> days = [1, 7, 30, 365];

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    _name.dispose();
    _watt.dispose();
    _quantity.dispose();
    super.dispose();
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

  double get watt => double.tryParse(_watt.text) ?? 0;
  int get quantity => int.tryParse(_quantity.text) ?? 0;

  // kWh for the selected period
  double get kwh => watt * quantity * _hours / 1000 * days[_period];

  // 1200.0 -> "1,200", 7.5 -> "7.5"
  String clean(num n) {
    final text = n == n.roundToDouble() ? n.toInt().toString() : n.toString();
    return text.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ",");
  }

  // whole pesos for big amounts, 2 decimals for small ones
  String money(double kwh) {
    final value = kwh * UserSession.rate;
    return value >= 100 ? UserSession.pesos(kwh) : value.toStringAsFixed(2);
  }

  Future<void> addToTracked() async {
    if (watt <= 0 || quantity <= 0 || _hours <= 0) {
      showStatusBanner(context, ["Enter the watts first."], false);
      return;
    }

    final added = await showDialog<bool>(
      context: context,
      builder: (context) => AddItemForm(
        name: _name.text.trim(),
        watt: clean(watt).replaceAll(",", ""),
        quantity: quantity.toString(),
        hours: clean(_hours),
      ),
    );

    if (added == true) {
      await UserSession.loadItems();
      if (!mounted) return;
      setState(() {});
      showStatusBanner(context, "Item added to your tracked items!", true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final primary = Color(int.parse(AppTheme.primaryColor));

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "Item Calculation",
                        style: TextStyle(
                          fontSize: 24.0,
                          color: Color(int.parse(AppTheme.secondaryColor)),
                          fontFamily: "Source Sans Pro",
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "₱",
                              style: TextStyle(
                                fontSize: 64.0,
                                fontFamily: "Source Sans Pro",
                                fontWeight: FontWeight.w900,
                                color: primary,
                              ),
                            ),
                            Text(
                              "${clean(watt)} W × ${quantity > 1 ? "$quantity × " : ""}${clean(_hours)}h × ${days[_period]}d",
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              money(kwh),
                              style: TextStyle(
                                color: Color(
                                  int.parse(AppTheme.secondaryColor),
                                ),
                                fontSize: 36.0,
                                fontFamily: "Source Sans Pro",
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                periodText[_period],
                                style: TextStyle(
                                  color: Color(
                                    int.parse(AppTheme.secondaryColor),
                                  ),
                                  fontSize: 12,
                                  fontFamily: "Source Sans Pro",
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  RowButton(
                    labels: labels,
                    selectedIndex: _period,
                    onSelected: (i) {
                      setState(() {
                        _period = i;
                      });
                    },
                  ),

                  Text(
                    UserSession.usingFallback
                        ? "Estimated rate ₱ ${UserSession.rate.toStringAsFixed(4)} / kWh (Meralco rates not loaded)"
                        : "₱ ${UserSession.rate.toStringAsFixed(4)} / kWh (Meralco ${UserSession.rateDate})",
                    style: TextStyle(
                      color: Color(int.parse(AppTheme.secondaryColor)),
                      fontSize: 12,
                      fontFamily: "Source Sans Pro",
                    ),
                  ),

                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Color(int.parse(AppTheme.cardPrimaryBG)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 14.0,
                      children: [
                        InputField(
                          label: "Appliance or Load Name",
                          hint: "e.g. Split-Type AC",
                          controller: _name,
                          onChanged: (_) => setState(() {}),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 14.0,
                          children: [
                            Expanded(
                              child: InputField(
                                label: "Power (Watts)",
                                hint: "e.g. 1200",
                                controller: _watt,
                                number: true,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            Expanded(
                              child: InputField(
                                label: "Quantity (Units)",
                                hint: "e.g. 1",
                                controller: _quantity,
                                number: true,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                FieldLabel("Daily Usage"),
                                Text(
                                  "${clean(_hours)} hrs / day",
                                  style: TextStyle(
                                    color: primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: "Source Sans Pro",
                                  ),
                                ),
                              ],
                            ),
                            Slider(
                              value: _hours,
                              min: 0,
                              max: 24,
                              divisions: 48,
                              activeColor: primary,
                              inactiveColor: Color(
                                int.parse(AppTheme.secondaryBackground),
                              ),
                              onChanged: (v) {
                                setState(() {
                                  _hours = v;
                                });
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        textStyle: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          fontFamily: "Source Sans Pro",
                        ),
                        backgroundColor: primary,
                        foregroundColor: Color(
                          int.parse(AppTheme.primaryBackground),
                        ),
                        fixedSize: Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: addToTracked,
                      child: Text("+  Add to Tracked Items"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
