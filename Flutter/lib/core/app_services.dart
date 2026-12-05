import '../data/profile_repository.dart';
import '../data/restaurant_repository.dart';
import '../data/review_repository.dart';
import '../data/submission_repository.dart';
import 'api/api_client.dart';
import 'app_settings.dart';
import 'profile_store.dart';
import 'saved_places_store.dart';
import 'services/auth_service.dart';
import 'services/upload_service.dart';

/// App-wide singletons. Replace them with a dependency-injection setup later if needed.
final ApiClient apiClient = ApiClient();
final RestaurantRepository restaurantRepository = RestaurantRepository(apiClient);
final ReviewRepository reviewRepository = ReviewRepository(apiClient);
final SubmissionRepository submissionRepository = SubmissionRepository(apiClient);
final ProfileRepository profileRepository = ProfileRepository(apiClient);
final AuthService authService = FirebaseAuthService();
final UploadService uploadService = UploadService();
final SavedPlacesStore savedPlacesStore = SavedPlacesStore(restaurantRepository);
final ProfileStore profileStore = ProfileStore(profileRepository);
AppSettings get appSettings => AppSettings.instance;
