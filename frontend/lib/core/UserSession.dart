import 'package:dio/dio.dart';

// core
import './TokenStorage.dart';

class UserSession {
  static const String baseUrl = String.fromEnvironment(
    "API_URL",
    defaultValue: "http://localhost:3000",
  );

  static String? token;
  static String? userId;
  static String? email;
  static String? firstName;
  static String? lastName;

  static List<Map<String, dynamic>> categories = [];
  static List<Map<String, dynamic>> items = [];

  static List<Map<String, dynamic>> rates = [];
  static double generationCharge = 0;
  static String rateDate = "";

  static double get dailyKwh => items.fold<double>(
    0,
    (sum, i) => sum + (i["dailyKwh"] as num).toDouble(),
  );

  static double get monthlyKwh => dailyKwh * 30;

  static Map<String, dynamic>? get bracket {
    if (rates.isEmpty) return null;

    return rates.reduce(
      (a, b) =>
          ((a["kwh"] as num) - monthlyKwh).abs() <=
              ((b["kwh"] as num) - monthlyKwh).abs()
          ? a
          : b,
    );
  }

  static const double fallbackRate = 15.0615;

  static bool get usingFallback => bracket == null;

  static double get rate =>
      (bracket?["rate"] as num?)?.toDouble() ?? fallbackRate;

  static String pesos(double kwh) {
    final whole = (kwh * rate).round().toString();
    return whole.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ",");
  }

  static Options get authOptions =>
      Options(headers: {"Authorization": "Bearer $token"});

  static Future<void> start(String newToken, Map<String, dynamic> user) async {
    token = newToken;
    _fillUser(user);
    await TokenStorage.save(newToken);
  }

  static Future<bool> restore() async {
    final saved = await TokenStorage.read();
    if (saved == null || saved.isEmpty) return false;

    try {
      final response = await Dio().post(
        "$baseUrl/api/auth/token-login",
        options: Options(headers: {"Authorization": "Bearer $saved"}),
      );

      final userData = response.data["user"];
      if (response.data["success"] == false || userData is! Map) {
        await clearSession();
        return false;
      }

      token = saved;
      _fillUser(Map<String, dynamic>.from(userData));
      return true;
    } catch (e) {
      await clearSession();
      return false;
    }
  }

  static Future<void> loadItems() async {
    final response = await Dio().get(
      "$baseUrl/api/items",
      options: authOptions,
    );

    items = List<Map<String, dynamic>>.from(response.data["items"]);
  }

  static Future<void> updateItem(int id, Map<String, dynamic> data) async {
    await Dio().put("$baseUrl/api/items/$id", data: data, options: authOptions);
  }

  static Future<void> deleteItem(int id) async {
    await Dio().delete("$baseUrl/api/items/$id", options: authOptions);
  }

  static Future<void> loadRates() async {
    final response = await Dio().get(
      "$baseUrl/api/rates",
      options: authOptions,
    );

    rates = List<Map<String, dynamic>>.from(response.data["rates"]);
    generationCharge = (response.data["generationCharge"] as num).toDouble();
    rateDate = response.data["date"] as String;
  }

  static void _fillUser(Map<String, dynamic> user) {
    userId = user["id"]?.toString();
    email = user["email"]?.toString();
    firstName = user["firstName"]?.toString();
    lastName = user["lastName"]?.toString();
  }

  static Future<void> clearSession() async {
    token = null;
    userId = null;
    email = null;
    firstName = null;
    lastName = null;
    categories = [];
    items = [];
    rates = [];
    generationCharge = 0;
    rateDate = "";
    await TokenStorage.clear();
  }
}
