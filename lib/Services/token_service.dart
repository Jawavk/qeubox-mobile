import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TokenService {
  String tokenKey = "token";
  String categoriesKey = "categories";
  String citiesKey = "cities";
  String featuredCompaniesKey = "featuredcompanies";

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user));
  }

  Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user');
    if (userString != null) {
      return jsonDecode(userString) as Map<String, dynamic>;
    }
    return null;
  }

  Future<void> removeStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<void> saveCategories(List<dynamic> categories) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(categoriesKey, jsonEncode(categories));
  }

  Future<List<dynamic>?> getCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final categoriesString = prefs.getString(categoriesKey);
    if (categoriesString != null) {
      return jsonDecode(categoriesString) as List<dynamic>;
    }
    return null;
  }

  Future<void> saveCities(List<dynamic> cities) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(citiesKey, jsonEncode(cities));
  }

  Future<List<dynamic>?> getCities() async {
    final prefs = await SharedPreferences.getInstance();
    final citiesString = prefs.getString(citiesKey);
    if (citiesString != null) {
      return jsonDecode(citiesString) as List<dynamic>;
    }
    return null;
  }

  Future<void> saveQboxEntitySno(int qboxEntitySno) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selectedQboxEntitySno', qboxEntitySno);
  }

  Future<int?> getQboxEntitySno() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('selectedQboxEntitySno');
  }
}