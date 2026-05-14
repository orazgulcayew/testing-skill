import 'package:coinalarm/core/api/api_response_model.dart';
import 'package:coinalarm/features/legal/data/models/legal_document.dart';

abstract class LegalRepository {
  Future<ApiResponse<LegalDocument>> getLegalDocument(String slug);
}
