import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class AIService {
  late ImageLabeler _imageLabeler;
  late OnDeviceTranslator _translator;
  bool _isTranslatorReady = false;

  AIService() {
    // 1. Labeler Options
    // Lowered threshold slightly to get more candidates to pick from
    final ImageLabelerOptions options = ImageLabelerOptions(confidenceThreshold: 0.5);
    _imageLabeler = ImageLabeler(options: options);

    // 2. Translator Options (English -> Turkish)
    final OnDeviceTranslatorModelManager modelManager = OnDeviceTranslatorModelManager();
    _translator = OnDeviceTranslator(sourceLanguage: TranslateLanguage.english, targetLanguage: TranslateLanguage.turkish);

    // Initial check and download
    _prepareTranslationModel(modelManager);
  }

  Future<void> _prepareTranslationModel(OnDeviceTranslatorModelManager modelManager) async {
    try {
      final bool response = await modelManager.isModelDownloaded(TranslateLanguage.turkish.bcpCode);
      if (!response) {
        print("Downloading Turkish translation model...");
        await modelManager.downloadModel(TranslateLanguage.turkish.bcpCode);
        print("Turkish model downloaded.");
      }
      _isTranslatorReady = true;
    } catch (e) {
      print("Error preparing translation model: $e");
    }
  }

  Future<String> analyzeImage(String imagePath) async {
    final InputImage inputImage = InputImage.fromFilePath(imagePath);
    
    try {
      final List<ImageLabel> labels = await _imageLabeler.processImage(inputImage);
      
      if (labels.isEmpty) {
        return "Bilinmiyor";
      }

      // Sort by confidence
      labels.sort((a, b) => b.confidence.compareTo(a.confidence));
      
      // Filter out too generic terms if we have better candidates
      // This is a simple heuristic: if we have multiple labels, ignore the "super generic" ones
      // unless they are the only ones.
      final List<String> stopWords = ["Material", "Product", "Rectangle", "Gadget", "Electronic device", "Computer hardware"];
      
      ImageLabel? bestLabel;
      for (var label in labels) {
        if (!stopWords.contains(label.label)) {
          bestLabel = label;
          break;
        }
      }
      // Fallback if all are stop words
      bestLabel ??= labels.first;

      String finalLabel = bestLabel.label;
      
      // Translate
      // Wait a bit if translator is still downloading (simple check)
      if (_isTranslatorReady) {
        final String translated = await _translator.translateText(finalLabel);
        // Capitalize first letter
        if (translated.isNotEmpty) {
           return translated[0].toUpperCase() + translated.substring(1);
        }
        return translated;
      } else {
        // Fallback or retry download? For now return English if not ready
        return finalLabel;
      }
    } catch (e) {
      print("AI Analysis Error: $e");
      return "Hata";
    }
  }

  void dispose() {
    _imageLabeler.close();
    _translator.close();
  }
}
