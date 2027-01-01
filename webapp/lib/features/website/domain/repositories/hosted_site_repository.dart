import 'package:webapp/features/website/domain/entities/hosted_site_link.dart';

abstract class HostedSiteRepository {
  Future<List<HostedSiteLink>> fetchHostedSites();
  Future<HostedSiteLink> addHostedSite({required String url, String? displayName});
  Future<void> deleteHostedSite(String id);
}