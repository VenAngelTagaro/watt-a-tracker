import 'package:flutter/material.dart';

// http
import "package:dio/dio.dart";

// core
import "../core/AppTheme.dart";
import "../core/UserSession.dart";

// components
import "./rowButtons.dart";

class AddItemForm extends StatefulWidget {
  final int? id;
  final String name;
  final String category;
  final String watt;
  final String quantity;
  final String hours;

  const AddItemForm({
    super.key,
    this.id,
    this.name = "",
    this.category = "",
    this.watt = "",
    this.quantity = "1",
    this.hours = "",
  });

  @override
  State<AddItemForm> createState() => _AddItemForm();
}

class _AddItemForm extends State<AddItemForm> {
  final _name = TextEditingController();
  final _category = TextEditingController();
  final _watt = TextEditingController();
  final _quantity = TextEditingController();
  final _hours = TextEditingController();

  final dio = Dio();

  List<String> _existing = [];
  String _error = "";
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name.text = widget.name;
    _category.text = widget.category;
    _watt.text = widget.watt;
    _quantity.text = widget.quantity;
    _hours.text = widget.hours;
    loadCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _watt.dispose();
    _quantity.dispose();
    _hours.dispose();
    super.dispose();
  }

  String errorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data["message"] is String) {
      return data["message"] as String;
    }
    if (e.response == null) {
      return "Can't reach the server. Is the backend running?";
    }
    return "Request failed (${e.response?.statusCode}).";
  }

  Future<void> loadCategories() async {
    try {
      Response response = await dio.get(
        "${UserSession.baseUrl}/api/items/categories",
        options: UserSession.authOptions,
      );

      if (!mounted) return;

      setState(() {
        _existing = [
          for (final c in response.data["categories"]) c["name"] as String,
        ];
      });
    } on DioException catch (e) {
      // iwan ko lang din to ha
    }
  }

  Future<void> addItem() async {
    final name = _name.text.trim();
    final category = _category.text.trim();
    final watt = double.tryParse(_watt.text.trim());
    final quantity = int.tryParse(_quantity.text.trim()) ?? 1;
    final hours = double.tryParse(_hours.text.trim());

    if (name.isEmpty || category.isEmpty) {
      setState(() => _error = "Enter the item name and category.");
      return;
    }
    if (watt == null || watt <= 0) {
      setState(() => _error = "Enter a valid watt amount.");
      return;
    }
    if (quantity < 1) {
      setState(() => _error = "Quantity must be at least 1.");
      return;
    }
    if (hours == null || hours <= 0 || hours > 24) {
      setState(() => _error = "Hours must be between 0 and 24.");
      return;
    }

    setState(() {
      _error = "";
      _saving = true;
    });

    final body = {
      "name": name,
      "category": category,
      "wattAmount": watt,
      "quantity": quantity,
      "hoursUsage": hours,
    };

    try {
      Response response = widget.id == null
          ? await dio.post(
              "${UserSession.baseUrl}/api/items",
              data: body,
              options: UserSession.authOptions,
            )
          : await dio.put(
              "${UserSession.baseUrl}/api/items/${widget.id}",
              data: body,
              options: UserSession.authOptions,
            );

      if (!mounted) return;

      if (response.data is Map && response.data["success"] != true) {
        setState(() {
          _saving = false;
          _error = response.data["message"]?.toString() ?? "Error";
        });
        return;
      }

      Navigator.pop(context, true);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = errorMessage(e);
      });
    }
  }

  Widget input(
    String label,
    String hint,
    TextEditingController controller, {
    bool number = false,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Color(int.parse(AppTheme.secondaryColor)),
            fontSize: 14,
            fontFamily: "Source Sans Pro",
            fontWeight: FontWeight.normal,
          ),
        ),
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: number
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          style: TextStyle(fontSize: 12.0),
          decoration: InputDecoration(
            filled: true,
            fillColor: Color(int.parse(AppTheme.secondaryColor)),
            hintText: hint,
            border: OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: Color(int.parse(AppTheme.primaryColor)),
                width: 2.0,
              ),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Color(int.parse(AppTheme.primaryBackground)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14.0,
            children: [
              Text(
                widget.id == null ? "Add Item" : "Edit Item",
                style: TextStyle(
                  fontSize: 24.0,
                  color: Color(int.parse(AppTheme.secondaryColor)),
                  fontFamily: "Source Sans Pro",
                  fontWeight: FontWeight.w900,
                ),
              ),

              input("Item Name", "Enter item name", _name),
              input(
                "Category",
                "Type a new category or pick one below",
                _category,
                onChanged: (_) => setState(() {}),
              ),

              if (_existing.isNotEmpty)
                RowButton(
                  labels: _existing,
                  selectedIndex: _existing.indexOf(_category.text.trim()),
                  onSelected: (i) {
                    setState(() {
                      _category.text = _existing[i];
                    });
                  },
                ),

              input("Watts", "Enter watt amount", _watt, number: true),
              input("Quantity", "Enter quantity", _quantity, number: true),
              input(
                "Hours of Usage (per day)",
                "Enter hours",
                _hours,
                number: true,
              ),

              if (_error.isNotEmpty)
                Text(_error, style: TextStyle(color: Colors.red, fontSize: 12)),

              Row(
                spacing: 10.0,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(
                          int.parse(AppTheme.secondaryBackground),
                        ),
                        foregroundColor: Color(
                          int.parse(AppTheme.secondaryColor),
                        ),
                        fixedSize: Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: _saving
                          ? null
                          : () => Navigator.pop(context, false),
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontFamily: "Source Sans Pro",
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(
                          int.parse(AppTheme.primaryColor),
                        ),
                        foregroundColor: Color(
                          int.parse(AppTheme.primaryBackground),
                        ),
                        fixedSize: Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: _saving ? null : addItem,
                      child: Text(
                        _saving
                            ? "Saving..."
                            : widget.id == null
                            ? "Add Item"
                            : "Save",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontFamily: "Source Sans Pro",
                        ),
                      ),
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
