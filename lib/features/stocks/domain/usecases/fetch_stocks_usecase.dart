import '../entities/stock.dart';
import '../repositories/stock_repository.dart';

class FetchStocksUsecase {
  final StockRepository repository;

  FetchStocksUsecase({required this.repository});

  Future<List<Stock>> call(List<String> symbols) async {
    return await repository.fetchStocks(symbols);
  }
}

class FetchStockUsecase {
  final StockRepository repository;

  FetchStockUsecase({required this.repository});

  Future<Stock> call(String symbol) async {
    return await repository.fetchStock(symbol);
  }
}
