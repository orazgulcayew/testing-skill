import 'package:coinalarm/core/api/api_client.dart';
import 'package:coinalarm/core/api/api_response_model.dart';
import 'package:coinalarm/features/version/data/models/version_info.dart';
import 'package:coinalarm/features/version/data/repositories/version_repository.dart';

class VersionRepositoryImpl implements VersionRepository {
  final ApiClient apiClient;

  VersionRepositoryImpl({required this.apiClient});

  @override
  Future<ApiResponse<VersionInfo>> checkVersion(String currentVersion) async {
    return await apiClient.get<VersionInfo>(
      '/public/version-check',
      headers: {'x-app-version': currentVersion},
      fromJson: (json) => VersionInfo.fromJson(json as Map<String, dynamic>),
    );
  }
}
