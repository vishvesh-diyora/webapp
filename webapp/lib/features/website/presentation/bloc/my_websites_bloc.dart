import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webapp/features/website/domain/repositories/hosted_site_repository.dart';
import 'package:webapp/features/website/domain/repositories/pending_website_repository.dart';
import 'package:webapp/features/website/domain/repositories/website_repository.dart';
import 'package:webapp/features/website/presentation/bloc/my_websites_state.dart';

export 'my_websites_state.dart';

class MyWebsitesBloc extends Bloc<MyWebsitesEvent, MyWebsitesState> {
  MyWebsitesBloc({
    required WebsiteRepository repository,
    required HostedSiteRepository hostedSiteRepository,
    required PendingWebsiteRepository pendingWebsiteRepository,
  })  : _repository = repository,
        _hostedSiteRepository = hostedSiteRepository,
        _pendingWebsiteRepository = pendingWebsiteRepository,
        super(const MyWebsitesLoading()) {
    on<MyWebsitesRequested>(_onRequested);
    on<MyWebsitesDeleted>(_onDeleted);
    on<HostedSiteAdded>(_onHostedSiteAdded);
    on<HostedSiteDeleted>(_onHostedSiteDeleted);
    on<PendingWebsitePlaced>(_onPendingWebsitePlaced);
    on<PendingWebsiteDeleted>(_onPendingWebsiteDeleted);
    add(const MyWebsitesRequested());
  }

  final WebsiteRepository _repository;
  final HostedSiteRepository _hostedSiteRepository;
  final PendingWebsiteRepository _pendingWebsiteRepository;

  Future<void> _onRequested(
    MyWebsitesRequested event,
    Emitter<MyWebsitesState> emit,
  ) async {
    emit(const MyWebsitesLoading());
    try {
      final websites = await _repository.fetchWebsites();
      final hostedSites = await _hostedSiteRepository.fetchHostedSites();
      final pendingOrders = await _pendingWebsiteRepository.fetchPendingOrders();
      emit(MyWebsitesReady(
        websites: websites,
        hostedSites: hostedSites,
        pendingOrders: pendingOrders,
      ));
    } catch (error) {
      emit(MyWebsitesFailure(error.toString()));
    }
  }

  Future<void> _onPendingWebsitePlaced(
    PendingWebsitePlaced event,
    Emitter<MyWebsitesState> emit,
  ) async {
    try {
      await _pendingWebsiteRepository.savePendingOrder(
        categoryType: event.categoryType,
        templateType: event.templateType,
        categoryTitle: event.categoryTitle,
        templateName: event.templateName,
        existingId: event.existingId,
      );
      await _emitReady(emit);
    } catch (error) {
      emit(MyWebsitesFailure(error.toString()));
    }
  }

  Future<void> _onPendingWebsiteDeleted(
    PendingWebsiteDeleted event,
    Emitter<MyWebsitesState> emit,
  ) async {
    try {
      await _pendingWebsiteRepository.deletePendingOrder(event.id);
      await _emitReady(emit);
    } catch (error) {
      emit(MyWebsitesFailure(error.toString()));
    }
  }

  Future<void> _onHostedSiteAdded(
    HostedSiteAdded event,
    Emitter<MyWebsitesState> emit,
  ) async {
    try {
      await _hostedSiteRepository.addHostedSite(
        url: event.url,
        displayName: event.displayName,
      );
      await _emitReady(emit);
    } catch (error) {
      emit(MyWebsitesFailure(error.toString()));
    }
  }

  Future<void> _onHostedSiteDeleted(
    HostedSiteDeleted event,
    Emitter<MyWebsitesState> emit,
  ) async {
    try {
      await _hostedSiteRepository.deleteHostedSite(event.id);
      await _emitReady(emit);
    } catch (error) {
      emit(MyWebsitesFailure(error.toString()));
    }
  }

  Future<void> _emitReady(Emitter<MyWebsitesState> emit) async {
    final websites = await _repository.fetchWebsites();
    final hostedSites = await _hostedSiteRepository.fetchHostedSites();
    final pendingOrders = await _pendingWebsiteRepository.fetchPendingOrders();
    emit(MyWebsitesReady(
      websites: websites,
      hostedSites: hostedSites,
      pendingOrders: pendingOrders,
    ));
  }

  Future<void> _onDeleted(
    MyWebsitesDeleted event,
    Emitter<MyWebsitesState> emit,
  ) async {
    try {
      await _repository.deleteWebsite(event.id);
      add(const MyWebsitesRequested());
    } catch (error) {
      emit(MyWebsitesFailure(error.toString()));
    }
  }
}
