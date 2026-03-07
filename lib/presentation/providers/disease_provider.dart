import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/utils/connectivity_service.dart';
import '../../core/utils/image_utils.dart';
import '../../data/repositories/disease_repository_impl.dart';
import '../../domain/models/disease_result.dart';
import '../../services/api_service.dart';
import '../../services/hive_service.dart';
import '../../services/tflite_service.dart';

/// State for the disease detection flow.
class DiseaseDetectionState {
  final bool isLoading;
  final DiseaseResult? result;
  final String? error;
  final File? selectedImage;

  const DiseaseDetectionState({
    this.isLoading = false,
    this.result,
    this.error,
    this.selectedImage,
  });

  DiseaseDetectionState copyWith({
    bool? isLoading,
    DiseaseResult? result,
    String? error,
    File? selectedImage,
  }) {
    return DiseaseDetectionState(
      isLoading: isLoading ?? this.isLoading,
      result: result ?? this.result,
      error: error,
      selectedImage: selectedImage ?? this.selectedImage,
    );
  }
}

/// Manages the complete disease detection workflow.
class DiseaseNotifier extends StateNotifier<DiseaseDetectionState> {
  final DiseaseRepositoryImpl _repository;

  DiseaseNotifier(this._repository) : super(const DiseaseDetectionState());

  final ImagePicker _picker = ImagePicker();

  /// Pick image from camera.
  Future<void> captureImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (picked != null) {
        state = state.copyWith(
          selectedImage: File(picked.path),
          error: null,
        );
        await _detectFromFile(File(picked.path));
      }
    } catch (e) {
      state = state.copyWith(error: 'Failed to capture image: $e');
    }
  }

  /// Pick image from gallery.
  Future<void> uploadImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (picked != null) {
        state = state.copyWith(
          selectedImage: File(picked.path),
          error: null,
        );
        await _detectFromFile(File(picked.path));
      }
    } catch (e) {
      state = state.copyWith(error: 'Failed to upload image: $e');
    }
  }

  Future<void> _detectFromFile(File imageFile) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final Uint8List imageBytes = await imageFile.readAsBytes();
      final compressed = await ImageUtils.compressImage(imageBytes);

      // Save a local copy.
      final appDir = await getApplicationDocumentsDirectory();
      final savedPath =
          '${appDir.path}/scans/scan_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedFile = File(savedPath);
      await savedFile.parent.create(recursive: true);
      await savedFile.writeAsBytes(compressed);

      final result = await _repository.detectDisease(compressed, savedPath);

      // Save to history.
      await HiveService.saveScanResult(result);

      state = state.copyWith(
        isLoading: false,
        result: result,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Detection failed: $e',
      );
    }
  }

  void clearResult() {
    state = const DiseaseDetectionState();
  }
}

/// Provider for disease detection.
final diseaseProvider =
    StateNotifierProvider<DiseaseNotifier, DiseaseDetectionState>((ref) {
  final repository = DiseaseRepositoryImpl(
    tfliteService: TfliteService(),
    apiService: ApiService(),
    connectivityService: ref.read(connectivityServiceProvider),
  );
  return DiseaseNotifier(repository);
});

/// Provider for scan history.
final scanHistoryProvider = StateNotifierProvider<ScanHistoryNotifier, List<DiseaseResult>>((ref) {
  return ScanHistoryNotifier();
});

class ScanHistoryNotifier extends StateNotifier<List<DiseaseResult>> {
  ScanHistoryNotifier() : super([]) {
    loadHistory();
  }

  void loadHistory() {
    state = HiveService.getScanHistory();
  }

  Future<void> deleteAt(int index) async {
    await HiveService.deleteScan(index);
    loadHistory();
  }

  Future<void> clearAll() async {
    await HiveService.clearScanHistory();
    state = [];
  }
}
