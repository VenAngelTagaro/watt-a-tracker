import "package:flutter/material.dart";

// core
import "../core/AppTheme.dart";
import "../core/UserSession.dart";

// components
import "../components/addItemForm.dart";
import "../components/rowButtons.dart";
import "../components/itemContainer.dart";
import "../components/statusSnackBar.dart";

class ItemScreen extends StatefulWidget {
  const ItemScreen({super.key});

  @override
  State<ItemScreen> createState() => _ItemScreen();
}

class _ItemScreen extends State<ItemScreen> {
  int _selected = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      await UserSession.loadItems();
    } catch (e) {
      // iwan ko lnag ha
    }

    if (!mounted) return;
    setState(() => _loading = false);
  }

  List<String> get labels {
    final categories = <String>{
      for (final i in UserSession.items) i["category"] as String,
    };
    return ["All", ...categories];
  }

  List<Map<String, dynamic>> get shownItems {
    if (_selected == 0 || _selected >= labels.length) return UserSession.items;
    return UserSession.items
        .where((i) => i["category"] == labels[_selected])
        .toList();
  }

  String clean(num n) =>
      n == n.roundToDouble() ? n.toInt().toString() : n.toString();

  Future<void> editItem(Map<String, dynamic> item) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AddItemForm(
        id: item["id"] as int,
        name: item["name"] as String,
        category: item["category"] as String,
        watt: clean(item["wattAmount"] as num),
        quantity: item["quantity"].toString(),
        hours: clean(item["hoursUsage"] as num),
      ),
    );

    if (saved == true) {
      await load();
      setState(() {
        if (_selected >= labels.length) _selected = 0;
      });
    }
  }

  Future<void> removeItem(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(int.parse(AppTheme.primaryBackground)),
        title: Text(
          "Remove item?",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontFamily: "Source Sans Pro",
            color: Color(int.parse(AppTheme.secondaryColor)),
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        content: Text(
          "${item["name"]} will be removed from your list.",
          style: TextStyle(color: Color(int.parse(AppTheme.secondaryColor))),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              "Cancel",
              style: TextStyle(
                color: Color(int.parse(AppTheme.primaryColor)),
                fontWeight: FontWeight.w600,
                fontFamily: "Source Sans Pro",
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              "Remove",
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
                fontFamily: "Source Sans Pro",
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await UserSession.deleteItem(item["id"] as int);
      await UserSession.loadItems();

      if (!mounted) return;

      setState(() {
        if (_selected >= labels.length) _selected = 0;
      });
    } catch (e) {
      if (!mounted) return;
      showStatusBanner(context, ["Could not remove the item."], false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14.0,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Item Category",
                  style: TextStyle(
                    fontSize: 24.0,
                    color: Color(int.parse(AppTheme.secondaryColor)),
                    fontFamily: "Source Sans Pro",
                    fontWeight: FontWeight.w900,
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(int.parse(AppTheme.primaryColor)),
                    foregroundColor: Color(
                      int.parse(AppTheme.primaryBackground),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () async {
                    final added = await showDialog<bool>(
                      context: context,
                      builder: (context) => const AddItemForm(),
                    );

                    if (added == true) {
                      await load();
                      setState(() => _selected = 0);
                    }
                  },
                  child: Text(
                    "Add Item",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontFamily: "Source Sans Pro",
                    ),
                  ),
                ),
              ],
            ),

            RowButton(
              labels: labels,
              selectedIndex: _selected,
              onSelected: (i) {
                setState(() {
                  _selected = i;
                });
              },
            ),

            if (UserSession.items.isEmpty)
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
                      "Tap Add Item to add your first appliance.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontFamily: "Source Sans Pro",
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                spacing: 12.0,
                children: [
                  for (final i in shownItems)
                    Stack(
                      children: [
                        ItemContainer(
                          name: i["name"] as String,
                          subtitle:
                              "${i["category"]} • ${i["quantity"]} × ${clean(i["wattAmount"] as num)}W",
                          price:
                              "${(i["dailyKwh"] as num).toStringAsFixed(2)} kWh",
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Row(
                            children: [
                              IconButton(
                                iconSize: 18,
                                color: Color(
                                  int.parse(AppTheme.secondaryColor),
                                ),
                                icon: Icon(Icons.edit),
                                onPressed: () => editItem(i),
                              ),
                              IconButton(
                                iconSize: 18,
                                color: Color(
                                  int.parse(AppTheme.secondaryColor),
                                ),
                                icon: Icon(Icons.close),
                                onPressed: () => removeItem(i),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
