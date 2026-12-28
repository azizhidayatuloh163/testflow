import '../../domain/entities/question.dart';
import '../../domain/entities/tryout_package.dart';
import '../../domain/repositories/tryout_repository.dart';
import '../datasources/tryout_local_ds.dart';

class TryoutRepositoryImpl implements TryoutRepository {
  final TryoutLocalDataSource localDataSource;
  TryoutRepositoryImpl(this.localDataSource);

  @override
  Future<List<TryoutPackage>> getTryoutPackages() async => localDataSource.fetchPackages();

  @override
  Future<List<Question>> getQuestions({
    required int packageId,
    String? sectionFilter,
  }) async =>
      localDataSource.fetchQuestions(
        packageId: packageId,
        sectionFilter: sectionFilter,
      );
}