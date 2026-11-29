import 'package:equatable/equatable.dart';

import '../../../data/models/movie_model.dart';

enum PersonDetailStatus { initial, loading, loaded, error }

class PersonDetailState extends Equatable {
  final PersonDetailStatus status;
  final PersonDetail? person;
  final String? errorMessage;

  const PersonDetailState({
    this.status = PersonDetailStatus.initial,
    this.person,
    this.errorMessage,
  });

  PersonDetailState copyWith({
    PersonDetailStatus? status,
    PersonDetail? person,
    String? errorMessage,
  }) {
    return PersonDetailState(
      status: status ?? this.status,
      person: person ?? this.person,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, person, errorMessage];
}
