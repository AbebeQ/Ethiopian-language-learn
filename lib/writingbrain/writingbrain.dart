import 'package:google_vision/google_vision.dart';

class WritingBrain {
  Future<void> extractTextFromImage(String imagepath) async {
    final googleVision = await GoogleVision.withJwt(
        "assets/client_secret_707723557463-oveiv9r8dqtn31046ncppobph8r16e1v.apps.googleusercontent.com.json");

    final requests = AnnotationRequests(requests: [
      AnnotationRequest(
        jsonImage: JsonImage.fromFilePath(imagepath),
        features: [Feature(maxResults: 10, type: AnnotationType.textDetection)],
      )
    ]);

    print('checking...');

    await googleVision.annotate(requests: requests);

    print('done.\n');
  }
}
