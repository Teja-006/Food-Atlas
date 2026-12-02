import '../data/restaurant_repository.dart';
import 'api/api_client.dart';
import 'services/auth_service.dart';
import 'services/upload_service.dart';

/// App-wide singletons.
final ApiClient apiClient = ApiClient();
final RestaurantRepository restaurantRepository = RestaurantRepository(apiClient);
final AuthService authService = FirebaseAuthService();
final UploadService uploadService = UploadService();
