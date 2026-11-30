import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import '../data/settings_store.dart';
import 'people_state.dart';

export 'people_state.dart';

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api, this._settings) : super(const PeopleLoading());
  final PeopleApi _api;
  final SettingsStore _settings; // T14: seed, page size, nats come from here

  /// Each load gets a number. If a newer load started while an older one was
  /// still waiting, the older answer is thrown away.
  int _request = 0;

  /// Loads page 1 with the STORED seed. Retry calls this -> same people.
  Future<void> load() async {
    final request = ++_request;
    emit(const PeopleLoading());
    try {
      final page = await _api.getPeople(
        seed: _settings.seed,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed || request != _request) return;
      emit(PeopleLoaded(page.people, seed: page.seed, page: page.page));
    } on ApiException catch (e) {
      if (!isClosed && request == _request) emit(PeopleError(e.message));
    }
  }

  /// T9 + T14: new seed = new people, and we SAVE it for the next start.
  Future<void> refresh() async {
    await _settings.setSeed(DateTime.now().millisecondsSinceEpoch.toString());
    await load();
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! PeopleLoaded || current.loadingMore) return;
    final request = _request;
    emit(PeopleLoaded(current.people,
        seed: current.seed, page: current.page, loadingMore: true));
    try {
      final next = await _api.getPeople(
        seed: current.seed,
        page: current.page + 1,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed || request != _request) return;
      emit(PeopleLoaded([...current.people, ...next.people],
          seed: current.seed, page: next.page));
    } on ApiException {
      if (!isClosed && request == _request) {
        emit(PeopleLoaded(current.people, seed: current.seed, page: current.page));
      }
    }
  }
}