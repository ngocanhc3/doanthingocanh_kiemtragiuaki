import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/news.dart';

class NewsProvider with ChangeNotifier {
  List<News> _items = [];
  List<News> _filteredItems = [];
  bool _isLoading = false;
  String _errorMessage = '';
  String _currentQuery = '';

  List<News> get items => _filteredItems;
  List<News> get favoriteItems => _items.where((item) => item.isFavorite).toList();
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> fetchNews() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts'));
      if (response.statusCode == 200) {
        final List<dynamic> listData = json.decode(response.body);
        _items = listData.map((data) => News.fromJson(data)).toList();
        _applySearch();
      } else {
        _errorMessage = 'Không thể tải dữ liệu từ máy chủ (${response.statusCode})';
      }
    } catch (error) {
      _errorMessage = 'Lỗi kết nối! Vui lòng kiểm tra mạng của bạn.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchNews(String query) {
    _currentQuery = query;
    _applySearch();
    notifyListeners();
  }

  void _applySearch() {
    if (_currentQuery.isEmpty) {
      _filteredItems = _items;
    } else {
      _filteredItems = _items
          .where((item) => item.title.toLowerCase().contains(_currentQuery.toLowerCase()))
          .toList();
    }
  }

  void toggleFavorite(int id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      _items[index].isFavorite = !_items[index].isFavorite;
      notifyListeners();
    }
  }
}
