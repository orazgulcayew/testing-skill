import 'package:coinalarm/core/api/api_response_model.dart';
import 'package:coinalarm/features/version/data/models/version_info.dart';

abstract class VersionRepository {
  Future<ApiResponse<VersionInfo>> checkVersion(String currentVersion);
}
