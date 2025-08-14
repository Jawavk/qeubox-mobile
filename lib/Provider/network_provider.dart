import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class NetworkProvider extends ChangeNotifier {
  bool _isOnline = true; // Initial state

  bool get isOnline => _isOnline;

  NetworkProvider() {
    _initializeNetworkListener();
  }

  void _initializeNetworkListener() {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      // Check if any of the connectivity results indicate an active connection
      _isOnline = results.any((result) => result != ConnectivityResult.none);
      notifyListeners(); // Notify UI of changes
    });
  }

  Future<void> checkInitialConnection() async {
    final results = await Connectivity().checkConnectivity();
    // Handle both single result and list of results for backward compatibility
    if (results is List<ConnectivityResult>) {
      _isOnline = results.any((result) => result != ConnectivityResult.none);
    } else {
      // For older versions that might still return a single result
      _isOnline = results != ConnectivityResult.none;
    }
    notifyListeners(); // Notify UI of changes
  }
}