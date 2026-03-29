import '../../domain/entities/stock.dart';
import '../../domain/repositories/stock_repository.dart';
import '../datasources/stock_remote_datasource.dart';

class StockRepositoryImpl implements StockRepository {
  final StockRemoteDataSource remoteDataSource;

  StockRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Stock>> fetchStocks(List<String> symbols) async {
    return await remoteDataSource.fetchStocks(symbols);
  }

  @override
  Future<Stock> fetchStock(String symbol) async {
    return await remoteDataSource.fetchStock(symbol);
  }
}
