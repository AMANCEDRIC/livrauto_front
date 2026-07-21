import 'package:flutter/foundation.dart';
import 'package:livrauto/core/models/wallet_summary_model.dart';
import 'package:livrauto/features/wallet/data/wallet_repository.dart';
import 'package:livrauto/services/api_service.dart';

class WalletProvider extends ChangeNotifier {
  final WalletRepository _repository;

  WalletProvider({WalletRepository? repository}) 
      : _repository = repository ?? WalletRepository(ApiService());

  WalletSummaryModel? _summary;
  bool _isLoading = false;
  String? _error;
  String _currentFilter = 'semaine';

  WalletSummaryModel? get summary => _summary;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentFilter => _currentFilter;

  Future<void> fetchSummary({String? filter}) async {
    if (filter != null) {
      _currentFilter = filter;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _summary = await _repository.getWalletSummary(_currentFilter);
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
