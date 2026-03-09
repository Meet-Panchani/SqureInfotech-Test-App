import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../apiService/ApiServices.dart';
import '../core/utils/AppStrings.dart';
import '../model/PeopleModel.dart';

enum FetchState { idle, loading, loadingMore, success, error }

class DashBoardProvider extends ChangeNotifier {
  List<Result> _peopleList = [];
  FetchState _fetchState = FetchState.idle;
  String _errorMessage = '';
  bool _hasMore = true;
  int _currentPage = 1;
  int _totalCount = 0;

  List<Result> get peopleList => List.unmodifiable(_peopleList);
  FetchState get fetchState => _fetchState;
  String get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;
  int get totalCount => _totalCount;

  bool get isInitialLoading => _fetchState == FetchState.loading;
  bool get isPaginating => _fetchState == FetchState.loadingMore;
  bool get hasError => _fetchState == FetchState.error;
  bool get isEmpty =>
      _fetchState == FetchState.success && _peopleList.isEmpty;

  Future<void> getPeople({bool loadMore = false}) async {
    if (_fetchState == FetchState.loading ||
        _fetchState == FetchState.loadingMore) {
      return;
    }
    if (loadMore && !_hasMore) return;

    if (loadMore) {
      _fetchState = FetchState.loadingMore;
    } else {
      _fetchState = FetchState.loading;
      _currentPage = 1;
      _hasMore = true;
      _peopleList = [];
      _errorMessage = '';
    }
    notifyListeners();

    try {
      final uri = Uri.parse('${APIServices.getPeopleURL}?page=$_currentPage');
      log('GET $uri');
      final response = await http.get(uri, headers: APIServices.defaultHeaders);
      log('${response.statusCode} | Page $_currentPage');

      if (response.statusCode == 200) {
        final model = peopleModelFromJson(response.body);
        _totalCount = model.count;
        _peopleList.addAll(model.results);
        if (model.next != null) {
          _currentPage++;
        } else {
          _hasMore = false;
        }
        _fetchState = FetchState.success;
      } else {
        _errorMessage =
            '${AppStrings.errorServerPrefix}${response.statusCode}${AppStrings.errorServerSuffix}';
        _fetchState = FetchState.error;
      }
    } on http.ClientException catch (e) {
      _errorMessage = '${AppStrings.errorNetwork}${e.message}';
      _fetchState = FetchState.error;
    } catch (e) {
      _errorMessage = AppStrings.errorGeneric;
      _fetchState = FetchState.error;
      log('Error: $e');
    } finally {
      notifyListeners();
    }
  }

  Future<void> retry() => getPeople();
}