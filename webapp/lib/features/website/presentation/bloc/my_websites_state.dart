import 'package:equatable/equatable.dart';
import 'package:webapp/features/website/domain/entities/hosted_site_link.dart';
import 'package:webapp/features/website/domain/entities/website_document.dart';

abstract class MyWebsitesEvent extends Equatable {
  const MyWebsitesEvent();

  @override
  List<Object?> get props => [];
}

class MyWebsitesRequested extends MyWebsitesEvent {
  const MyWebsitesRequested();
}

class MyWebsitesDeleted extends MyWebsitesEvent {
  const MyWebsitesDeleted(this.id);
  final String id;

  @override
  List<Object?> get props => [id];
}

class HostedSiteAdded extends MyWebsitesEvent {
  const HostedSiteAdded({required this.url, this.displayName});

  final String url;
  final String? displayName;

  @override
  List<Object?> get props => [url, displayName];
}

class HostedSiteDeleted extends MyWebsitesEvent {
  const HostedSiteDeleted(this.id);
  final String id;

  @override
  List<Object?> get props => [id];
}

abstract class MyWebsitesState extends Equatable {
  const MyWebsitesState();

  @override
  List<Object?> get props => [];
}

class MyWebsitesLoading extends MyWebsitesState {
  const MyWebsitesLoading();
}

class MyWebsitesReady extends MyWebsitesState {
  const MyWebsitesReady({
    required this.websites,
    required this.hostedSites,
  });

  final List<WebsiteDocument> websites;
  final List<HostedSiteLink> hostedSites;

  @override
  List<Object?> get props => [websites, hostedSites];
}

class MyWebsitesFailure extends MyWebsitesState {
  const MyWebsitesFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
