import 'package:flutter/material.dart';
import '../models/yard.dart';
import '../models/product.dart';
import '../models/booking.dart';
import '../services/api_service.dart';

class YardsProvider extends ChangeNotifier {
  List<Yard> _yards = [];
  List<Yard> _featuredYards = [];
  Yard? _currentYard;
  List<RoomType> _rooms = [];
  List<Review> _reviews = [];
  List<Product> _products = [];
  List<Booking> _bookings = [];
  bool _isLoading = false;
  String? _error;

  List<Yard> get yards => _yards;
  List<Yard> get featuredYards => _featuredYards;
  Yard? get currentYard => _currentYard;
  List<RoomType> get rooms => _rooms;
  List<Review> get reviews => _reviews;
  List<Product> get products => _products;
  List<Booking> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadYards({bool featured = false}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final endpoint = featured ? '/yards?featured=1' : '/yards';
      final response = await ApiService.get(endpoint, auth: false);
      
      if (response['success'] == true) {
        _yards = (response['list'] as List)
            .map((y) => Yard.fromJson(y))
            .toList();
        _featuredYards = _yards.where((y) => y.isFeatured).toList();
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadYardDetail(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      // 尝试多种返回格式兼容
      final response = await ApiService.get('/yards/$id', auth: false);
      
      if (response['success'] == true) {
        // 兼容 response['yard'] 和 response['data'] 两种格式
        final yardData = response['yard'] ?? response['data'];
        if (yardData != null) {
          _currentYard = Yard.fromJson(yardData);
          _rooms = (yardData['rooms'] as List?)
              ?.map((r) => RoomType.fromJson(r))
              .toList() ?? [];
          _reviews = (yardData['reviews'] as List?)
              ?.map((r) => Review.fromJson(r))
              .toList() ?? [];
        }
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/products', auth: false);
      
      if (response['success'] == true) {
        _products = (response['list'] as List)
            .map((p) => Product.fromJson(p))
            .toList();
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createBooking({
    required int yardId,
    int? roomId,
    required DateTime checkIn,
    required DateTime checkOut,
    String? guestName,
    String? guestPhone,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post('/bookings', body: {
        'yardId': yardId,
        'roomId': roomId,
        'checkIn': checkIn.toIso8601String().split('T')[0],
        'checkOut': checkOut.toIso8601String().split('T')[0],
        'guestName': guestName,
        'guestPhone': guestPhone,
      });
      
      _isLoading = false;
      notifyListeners();
      return response['success'] == true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadMyBookings() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/bookings');
      
      if (response['success'] == true) {
        _bookings = (response['list'] as List)
            .map((b) => Booking.fromJson(b))
            .toList();
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
