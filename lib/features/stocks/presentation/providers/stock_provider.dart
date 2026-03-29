import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../../../core/constants/app_constants.dart';
import '../../data/datasources/stock_remote_datasource.dart';
import '../../data/repositories/stock_repository_impl.dart';
import '../../domain/entities/stock.dart';
import '../../domain/repositories/stock_repository.dart';
import '../../domain/usecases/fetch_stocks_usecase.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  return http.Client();
});

final stockRemoteDataSourceProvider = Provider<StockRemoteDataSource>((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return StockRemoteDataSourceImpl(httpClient: httpClient);
});

final stockRepositoryProvider = Provider<StockRepository>((ref) {
  final remoteDataSource = ref.watch(stockRemoteDataSourceProvider);
  return StockRepositoryImpl(remoteDataSource: remoteDataSource);
});

final fetchStocksUsecaseProvider = Provider<FetchStocksUsecase>((ref) {
  final repository = ref.watch(stockRepositoryProvider);
  return FetchStocksUsecase(repository: repository);
});

final stocksProvider = FutureProvider<List<Stock>>((ref) async {
  final usecase = ref.watch(fetchStocksUsecaseProvider);
  return await usecase(AppConstants.defaultStocks);
});


class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) {
    state = value;
  }

  void clear() {
    state = '';
  }
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

final filteredStocksProvider = Provider<List<Stock>>((ref) {
  final stocksAsync = ref.watch(stocksProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase();

  return stocksAsync.when(
    data: (stocks) {
      if (query.isEmpty) return stocks;

      return stocks.where((stock) {
        return stock.name.toLowerCase().contains(query) ||
               stock.symbol.toLowerCase().contains(query);
      }).toList();
    },
    loading: () => [],
    error: (_, _) => [],
  );
});