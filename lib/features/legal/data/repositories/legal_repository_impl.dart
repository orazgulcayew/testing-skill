import 'package:coinalarm/core/api/api_client.dart';
import 'package:coinalarm/core/api/api_response_model.dart';
import 'package:coinalarm/features/legal/data/models/legal_document.dart';
import 'package:coinalarm/features/legal/data/repositories/legal_repository.dart';

class LegalRepositoryImpl implements LegalRepository {
  final ApiClient apiClient;

  LegalRepositoryImpl({required this.apiClient});

  @override
  Future<ApiResponse<LegalDocument>> getLegalDocument(String slug) async {
    final response = await apiClient.get<LegalDocument>(
      '/public/legal/$slug',
      fromJson: (json) => LegalDocument.fromJson(json as Map<String, dynamic>),
    );

    return response;
  }
}
