import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/season_record.dart';
import '../models/rokad.dart';
import '../models/majoor_upad.dart';
import '../models/anaj_upad.dart';
import '../models/general_kharcha.dart';
import '../models/product_sale.dart';
import '../models/apmc_price.dart';

class ApiService {
  static const String baseUrl = 'https://kheduthisab.arcenix.xyz/api.php';

  static dynamic _parseJson(String body) {
    try {
      final match = RegExp(r'(\{.*\}|\[.*\])', dotAll: true).firstMatch(body);
      if (match != null) {
        return json.decode(match.group(0)!);
      }
      return json.decode(body);
    } catch (e) {
      throw FormatException('Failed to parse API response: $body');
    }
  }

  static Map<String, String> get _headers => {
    "Content-Type": "application/json; charset=UTF-8",
    if (!kIsWeb)
      "User-Agent": "Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/80.0.3987.149 Mobile Safari/537.36",
  };

  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?action=login'),
        headers: _headers,
        body: json.encode({"email": email, "password": password}),
      ).timeout(const Duration(seconds: 15));
      
      return _parseJson(response.body);
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> signup(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?action=signup'),
        headers: _headers,
        body: json.encode({"name": name, "email": email, "password": password}),
      ).timeout(const Duration(seconds: 15));
      
      return _parseJson(response.body);
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?action=forgot_password'),
        headers: _headers,
        body: json.encode({"email": email}),
      ).timeout(const Duration(seconds: 15));
      
      return _parseJson(response.body);
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> resetPassword(String email, String otp, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?action=reset_password'),
        headers: _headers,
        body: json.encode({"email": email, "otp": otp, "newPassword": newPassword}),
      ).timeout(const Duration(seconds: 15));
      
      return _parseJson(response.body);
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  static Future<List<SeasonRecord>> getSeasons(int userId, {bool fromCache = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'seasons_$userId';
    
    if (fromCache) {
      if (prefs.containsKey(cacheKey)) {
        try {
          final cachedString = prefs.getString(cacheKey);
          if (cachedString != null) {
            final data = json.decode(cachedString);
            return (data as List).map((e) => SeasonRecord.fromMap(e)).toList();
          }
        } catch (_) {}
      }
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl?action=get_seasons&userId=$userId'),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        prefs.setString(cacheKey, response.body);
        List data = _parseJson(response.body);
        return data.map((e) => SeasonRecord.fromMap(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<int?> saveSeason(SeasonRecord record, int userId) async {
    try {
      final map = record.toMap();
      map['userId'] = userId;
      
      final response = await http.post(
        Uri.parse('$baseUrl?action=save_season'),
        headers: _headers,
        body: json.encode(map),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = _parseJson(response.body);
        if (data['success'] == true) {
          return int.parse(data['id'].toString());
        }
      }
    } catch (e) {
      print("Save Season Error: $e");
    }
    return null;
  }

  static Future<List<Rokad>> getRokad(int seasonId, {bool fromCache = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'rokad_$seasonId';
    if (fromCache) {
      if (prefs.containsKey(cacheKey)) {
        try {
          final data = json.decode(prefs.getString(cacheKey)!);
          return (data as List).map((e) => Rokad.fromMap(e)).toList();
        } catch (_) {}
      }
      return [];
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?action=get_rokad&seasonId=$seasonId'),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        prefs.setString(cacheKey, response.body);
        List data = _parseJson(response.body);
        return data.map((e) => Rokad.fromMap(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<int?> saveRokad(Rokad rokad) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?action=save_rokad'),
        headers: _headers,
        body: json.encode(rokad.toMap()),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = _parseJson(response.body);
        if (data['success'] == true) {
          return int.parse(data['id'].toString());
        }
      }
    } catch (e) {
      print("Save Rokad Error: $e");
    }
    return null;
  }

  static Future<List<MajoorUpad>> getMajoor(int seasonId, {bool fromCache = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'majoor_$seasonId';
    if (fromCache) {
      if (prefs.containsKey(cacheKey)) {
        try {
          final data = json.decode(prefs.getString(cacheKey)!);
          return (data as List).map((e) => MajoorUpad.fromMap(e)).toList();
        } catch (_) {}
      }
      return [];
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?action=get_majoor&seasonId=$seasonId'),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        prefs.setString(cacheKey, response.body);
        List data = _parseJson(response.body);
        return data.map((e) => MajoorUpad.fromMap(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<int?> saveMajoor(MajoorUpad majoor) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?action=save_majoor'),
        headers: _headers,
        body: json.encode(majoor.toMap()),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = _parseJson(response.body);
        if (data['success'] == true) {
          return int.parse(data['id'].toString());
        }
      }
    } catch (e) {
      print("Save Majoor Error: $e");
    }
    return null;
  }

  static Future<List<AnajUpad>> getAnaj(int seasonId, {bool fromCache = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'anaj_$seasonId';
    if (fromCache) {
      if (prefs.containsKey(cacheKey)) {
        try {
          final data = json.decode(prefs.getString(cacheKey)!);
          return (data as List).map((e) => AnajUpad.fromMap(e)).toList();
        } catch (_) {}
      }
      return [];
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?action=get_anaj&seasonId=$seasonId'),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        prefs.setString(cacheKey, response.body);
        List data = _parseJson(response.body);
        return data.map((e) => AnajUpad.fromMap(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<int?> saveAnaj(AnajUpad anaj) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?action=save_anaj'),
        headers: _headers,
        body: json.encode(anaj.toMap()),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = _parseJson(response.body);
        if (data['success'] == true) {
          return int.parse(data['id'].toString());
        }
      }
    } catch (e) {
      print("Save Anaj Error: $e");
    }
    return null;
  }

  static Future<List<GeneralKharcha>> getKharcha(int seasonId, {bool fromCache = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'kharcha_$seasonId';
    if (fromCache) {
      if (prefs.containsKey(cacheKey)) {
        try {
          final data = json.decode(prefs.getString(cacheKey)!);
          return (data as List).map((e) => GeneralKharcha.fromMap(e)).toList();
        } catch (_) {}
      }
      return [];
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?action=get_kharcha&seasonId=$seasonId'),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        prefs.setString(cacheKey, response.body);
        List data = _parseJson(response.body);
        return data.map((e) => GeneralKharcha.fromMap(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<int?> saveKharcha(GeneralKharcha kharcha) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?action=save_kharcha'),
        headers: _headers,
        body: json.encode(kharcha.toMap()),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = _parseJson(response.body);
        if (data['success'] == true) {
          return int.parse(data['id'].toString());
        }
      }
    } catch (e) {
      print("Save Kharcha Error: $e");
    }
    return null;
  }

  static Future<List<ProductSale>> getSales(int seasonId, {bool fromCache = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'sales_$seasonId';
    if (fromCache) {
      if (prefs.containsKey(cacheKey)) {
        try {
          final data = json.decode(prefs.getString(cacheKey)!);
          return (data as List).map((e) => ProductSale.fromMap(e)).toList();
        } catch (_) {}
      }
      return [];
    }
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?action=get_sales&seasonId=$seasonId'),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        prefs.setString(cacheKey, response.body);
        List data = _parseJson(response.body);
        return data.map((e) => ProductSale.fromMap(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<int?> saveSale(ProductSale sale) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?action=save_sale'),
        headers: _headers,
        body: json.encode(sale.toMap()),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = _parseJson(response.body);
        if (data['success'] == true) {
          return int.parse(data['id'].toString());
        }
      }
    } catch (e) {
      print("Save Sale Error: $e");
    }
    return null;
  }

  static Future<bool> deleteRecord(String table, int id) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl?action=delete_record'),
        headers: _headers,
        body: json.encode({"table": table, "id": id}),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = _parseJson(response.body);
        return data['success'] == true;
      }
    } catch (_) {}
    return false;
  }

  // APMC Prices endpoints
  static Future<Map<String, dynamic>> syncApmcPrices() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl?action=sync_apmc_prices'),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        return _parseJson(response.body);
      }
    } catch (e) {
      print("Sync APMC Error: $e");
    }
    return {"success": false, "inserted": 0};
  }

  static Future<List<ApmcPrice>> getApmcPrices({String? market, String? commodity, String? date, bool fromCache = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'apmc_prices_${market}_${commodity}_$date';
    
    if (fromCache) {
      if (prefs.containsKey(cacheKey)) {
        try {
          final data = json.decode(prefs.getString(cacheKey)!);
          if (data['success'] == true && data['prices'] != null) {
            return (data['prices'] as List).map((e) => ApmcPrice.fromMap(e)).toList();
          }
        } catch (_) {}
      }
      return [];
    }

    try {
      String query = '$baseUrl?action=get_apmc_prices';
      if (market != null && market.isNotEmpty) query += '&market=${Uri.encodeComponent(market)}';
      if (commodity != null && commodity.isNotEmpty) query += '&commodity=${Uri.encodeComponent(commodity)}';
      if (date != null && date.isNotEmpty) query += '&date=${Uri.encodeComponent(date)}';

      final response = await http.get(
        Uri.parse(query),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        prefs.setString(cacheKey, response.body);
        final data = _parseJson(response.body);
        if (data['success'] == true && data['prices'] != null) {
          return (data['prices'] as List).map((e) => ApmcPrice.fromMap(e)).toList();
        }
      }
    } catch (e) {
      print("Get APMC Prices Error: $e");
    }
    return [];
  }

  static Future<List<String>> getApmcMarkets({bool fromCache = false}) async {
    final prefs = await SharedPreferences.getInstance();
    const cacheKey = 'apmc_markets';

    if (fromCache) {
      if (prefs.containsKey(cacheKey)) {
        try {
          final data = json.decode(prefs.getString(cacheKey)!);
          if (data['success'] == true && data['markets'] != null) {
            return List<String>.from(data['markets']);
          }
        } catch (_) {}
      }
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl?action=get_apmc_markets'),
        headers: _headers,
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        prefs.setString(cacheKey, response.body);
        final data = _parseJson(response.body);
        if (data['success'] == true && data['markets'] != null) {
          return List<String>.from(data['markets']);
        }
      }
    } catch (e) {
      print("Get APMC Markets Error: $e");
    }
    return [];
  }
}
