import 'package:webapp/features/website/domain/entities/pending_website_order.dart';

abstract class PendingWebsiteRepository {
  Future<List<PendingWebsiteOrder>> fetchPendingOrders();

  Future<PendingWebsiteOrder> savePendingOrder({
    required int categoryType,
    required int templateType,
    required String categoryTitle,
    required String templateName,
    String? existingId,
  });

  Future<void> deletePendingOrder(String id);
}