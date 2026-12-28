import '../../domain/entities/tryout_package.dart';

class TryoutPackageModel extends TryoutPackage {
  const TryoutPackageModel({
    required super.id,
    required super.title,
    required super.track,
    required super.badgeLabel,
    super.eyebrowLabel,
    super.simulationLabel,
    required super.totalQuestions,
    required super.durationMinutes,
    required super.difficulty,
    required super.isPurpleAccent,
    super.compositions,
  });
}