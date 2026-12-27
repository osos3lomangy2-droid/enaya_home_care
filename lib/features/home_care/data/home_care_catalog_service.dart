import '../../../core/logging/app_logger.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

/// Immutable snapshot of the Home Care catalog returned by Odoo.
class HomeCareCatalogData {
  final List<Map<String, dynamic>> services;
  final List<Map<String, dynamic>> packages;
  final DateTime fetchedAt;

  const HomeCareCatalogData({
    required this.services,
    required this.packages,
    required this.fetchedAt,
  });

  bool get isEmpty => services.isEmpty && packages.isEmpty;

  /// Returns services for a specific [category] sorted with paid services first.
  List<Map<String, dynamic>> servicesForCategory(String category) {
    final filtered = services
        .where((s) => (s['category'] ?? '').toString() == category)
        .toList();
    filtered.sort((a, b) {
      final pa = ((a['price'] as num?) ?? 0).toDouble();
      final pb = ((b['price'] as num?) ?? 0).toDouble();
      if (pa == 0 && pb > 0) return 1;
      if (pb == 0 && pa > 0) return -1;
      return pa.compareTo(pb);
    });
    return filtered;
  }
}

/// Shared catalog repository with 10-minute in-memory TTL cache and in-flight
/// request deduplication. Eliminates duplicate `/api/homecare/catalog` calls
/// across Home, Catalog, and Booking screens.
class HomeCareCatalogService {
  static final HomeCareCatalogService instance = HomeCareCatalogService();

  final ApiClient _apiClient;
  final Duration ttl;
  final DateTime Function() _now;

  HomeCareCatalogData? _cache;
  Future<HomeCareCatalogData>? _inFlight;

  HomeCareCatalogService({
    ApiClient? apiClient,
    this.ttl = const Duration(minutes: 10),
    DateTime Function()? now,
  })  : _apiClient = apiClient ?? ApiClient(),
        _now = now ?? DateTime.now;

  HomeCareCatalogData? get cachedData => _cache;

  bool get hasFreshCache {
    final c = _cache;
    if (c == null) return false;
    return _now().difference(c.fetchedAt) < ttl;
  }

  /// Returns cached catalog if within [ttl], otherwise fetches from Odoo.
  /// Concurrent callers share a single in-flight network request.
  Future<HomeCareCatalogData> getCatalog({bool forceRefresh = false}) {
    if (!forceRefresh && hasFreshCache) {
      return Future.value(_cache!);
    }
    if (!forceRefresh && _inFlight != null) {
      return _inFlight!;
    }

    late final Future<HomeCareCatalogData> future;
    future = _fetchFromServer().then(
      (value) {
        if (identical(_inFlight, future)) _inFlight = null;
        return value;
      },
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_inFlight, future)) _inFlight = null;
        Error.throwWithStackTrace(error, stackTrace);
      },
    );
    _inFlight = future;
    return future;
  }

  Future<HomeCareCatalogData> _fetchFromServer() async {
    final url = ApiEndpoints.homeCareCatalog;
    try {
      final json = await _apiClient.getJson(url);
      final rawServices = (json['services'] as List?) ?? const [];
      final rawPackages = (json['packages'] as List?) ?? const [];

      final services = rawServices
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final packages = rawPackages
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      final data = HomeCareCatalogData(
        services: services,
        packages: packages,
        fetchedAt: _now(),
      );
      _cache = data;
      return data;
    } catch (e, st) {
      AppLogger.warn('HomeCareCatalogService', 'Failed to load catalog', e);
      if (_cache != null) {
        // Return stale cache only when caller didn't explicitly fail? Better to
        // rethrow so UI can show offline retry if needed; keep stale cache for fallback.
        AppLogger.info('HomeCareCatalogService', 'Stale cache available (${_cache!.services.length} services)');
      }
      Error.throwWithStackTrace(e, st);
    }
  }

  void clearCache() {
    _cache = null;
    _inFlight = null;
  }
}
