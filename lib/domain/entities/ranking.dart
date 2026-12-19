import 'package:equatable/equatable.dart';

class Ranking extends Equatable {
  final int rank;
  final String name;
  final int points;
  final bool isCurrentUser;

  const Ranking({
    required this.rank,
    required this.name,
    required this.points,
    this.isCurrentUser = false,
  });

  @override
  List<Object?> get props => [rank, name, points, isCurrentUser];
}
