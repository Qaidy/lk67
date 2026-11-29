import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/tmdb_repository.dart';
import 'person_detail_state.dart';

class PersonDetailCubit extends Cubit<PersonDetailState> {
  final TmdbRepository _repository;

  PersonDetailCubit(this._repository) : super(const PersonDetailState());

  Future<void> loadPerson(int personId) async {
    emit(state.copyWith(status: PersonDetailStatus.loading));
    try {
      final person = await _repository.getPersonDetail(personId);
      emit(state.copyWith(status: PersonDetailStatus.loaded, person: person));
    } catch (e) {
      emit(
        state.copyWith(
          status: PersonDetailStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
