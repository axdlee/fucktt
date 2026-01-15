// ignore_for_file: prefer_const_constructors
// ignore_for_file: avoid_dynamic_calls
// ignore_for_file: undefined_method
// ignore_for_file: undefined_hidden_name
import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/abstract/i_image_processor.dart';
import 'package:value_filter/services/image_processor/image_processor.dart'
    hide ImageProcessingException;
import 'package:value_filter/services/cache/cache_manager.dart';
import 'dart:typed_data';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:hive/hive.dart';

void main() {
  group('ImageProcessor', () {
    late ImageProcessor imageProcessor;
    late CacheManager cacheManager;
    late Uint8List testImage;
    late Uint8List invalidImage;

    setUpAll(() {
      final testDir = Directory.systemTemp.createTempSync('hive_test');
      Hive.init(testDir.path);
    });

    setUp(() {
      cacheManager = CacheManager();
      imageProcessor = ImageProcessor(cacheManager);
      // Create a simple test image (PNG format) using image package
      final image = img.Image(width: 100, height: 100);
      // Fill with a simple pattern
      for (int y = 0; y < image.height; y++) {
        for (int x = 0; x < image.width; x++) {
          image.setPixelRgba(x, y, x % 255, y % 255, (x + y) % 255, 255);
        }
      }
      testImage = Uint8List.fromList(img.encodePng(image));

      // Create an invalid image (random bytes that won't decode)
      invalidImage = Uint8List.fromList(List.generate(100, (i) => i % 256));
    });

    group('Initialization', () {
      test('should have default pipelineSteps empty', () {
        expect(imageProcessor.pipelineSteps, isEmpty);
      });

      test('should have default compressionFormat webp', () {
        expect(imageProcessor.compressionFormat, CompressionFormat.webp);
      });

      test('should have default qualityLevel 85', () {
        expect(imageProcessor.qualityLevel, equals(85));
      });

      test('should have default maxDimension 8192', () {
        expect(imageProcessor.maxDimension, equals(8192));
      });
    });

    group('Configuration', () {
      test('should set quality level within range', () {
        imageProcessor.setQualityLevel(50);
        expect(imageProcessor.qualityLevel, equals(50));
      });

      test('should throw ArgumentError for quality < 0', () {
        expect(
          () => imageProcessor.setQualityLevel(-1),
          throwsArgumentError,
        );
      });

      test('should throw ArgumentError for quality > 100', () {
        expect(
          () => imageProcessor.setQualityLevel(101),
          throwsArgumentError,
        );
      });

      test('should set max dimension within range', () {
        imageProcessor.setMaxDimension(800);
        expect(imageProcessor.maxDimension, equals(800));
      });

      test('should throw ArgumentError for dimension < 100', () {
        expect(
          () => imageProcessor.setMaxDimension(99),
          throwsArgumentError,
        );
      });

      test('should throw ArgumentError for dimension > 8192', () {
        expect(
          () => imageProcessor.setMaxDimension(8193),
          throwsArgumentError,
        );
      });
    });

    group('Preprocess', () {
      test('should throw ArgumentError for empty image data', () async {
        expect(
          () => imageProcessor.preprocess(Uint8List(0)),
          throwsArgumentError,
        );
      });

      test('should return Uint8List for valid image', () async {
        final result = await imageProcessor.preprocess(testImage);
        expect(result, isA<Uint8List>());
        expect(result.isNotEmpty, isTrue);
      });

      test('should handle simple test image', () async {
        final result = await imageProcessor.preprocess(testImage);
        expect(result.length, greaterThan(0));
      });

      test('should throw exception for invalid image', () async {
        expect(
          () => imageProcessor.preprocess(invalidImage),
          throwsException,
        );
      });
    });

    group('PreprocessBatch', () {
      test('should throw ArgumentError for empty list', () async {
        expect(
          () => imageProcessor.preprocessBatch([]),
          throwsArgumentError,
        );
      });

      test('should process multiple images', () async {
        final images = [testImage, testImage, testImage];
        final results = await imageProcessor.preprocessBatch(images);

        expect(results, hasLength(3));
        expect(results.every((r) => r.isNotEmpty), isTrue);
      });

      test('should continue on individual failures', () async {
        final images = [testImage, invalidImage, testImage];
        final results = await imageProcessor.preprocessBatch(images);

        // Should process the valid ones and continue on failure
        expect(results.length, lessThan(3));
      });
    });

    group('CropEdges', () {
      test('should throw ArgumentError for empty image', () {
        expect(
          () => imageProcessor.cropEdges(Uint8List(0)),
          throwsArgumentError,
        );
      });

      test('should crop edges with default padding', () {
        final result = imageProcessor.cropEdges(testImage);
        expect(result, isA<Uint8List>());
        expect(result.isNotEmpty, isTrue);
      });

      test('should crop edges with custom padding', () {
        final result = imageProcessor.cropEdges(testImage, padding: 20);
        expect(result, isA<Uint8List>());
        expect(result.isNotEmpty, isTrue);
      });

      test('should throw exception for invalid image', () {
        expect(
          () => imageProcessor.cropEdges(invalidImage),
          throwsException,
        );
      });
    });

    group('ToGrayscale', () {
      test('should throw ArgumentError for empty image', () {
        expect(
          () => imageProcessor.toGrayscale(Uint8List(0)),
          throwsArgumentError,
        );
      });

      test('should convert image to grayscale', () {
        final result = imageProcessor.toGrayscale(testImage);
        expect(result, isA<Uint8List>());
        expect(result.isNotEmpty, isTrue);
      });

      test('should throw exception for invalid image', () {
        expect(
          () => imageProcessor.toGrayscale(invalidImage),
          throwsException,
        );
      });
    });

    group('HistogramEqualize', () {
      test('should throw ArgumentError for empty image', () {
        expect(
          () => imageProcessor.histogramEqualize(Uint8List(0)),
          throwsArgumentError,
        );
      });

      test('should equalize image histogram', () {
        final result = imageProcessor.histogramEqualize(testImage);
        expect(result, isA<Uint8List>());
        expect(result.isNotEmpty, isTrue);
      });

      test('should throw exception for invalid image', () {
        expect(
          () => imageProcessor.histogramEqualize(invalidImage),
          throwsException,
        );
      });
    });

    group('WaveletDenoise', () {
      test('should throw ArgumentError for empty image', () {
        expect(
          () => imageProcessor.waveletDenoise(Uint8List(0)),
          throwsArgumentError,
        );
      });

      test('should denoise image with default threshold', () {
        final result = imageProcessor.waveletDenoise(testImage);
        expect(result, isA<Uint8List>());
        expect(result.isNotEmpty, isTrue);
      });

      test('should denoise image with custom threshold', () {
        final result =
            imageProcessor.waveletDenoise(testImage, threshold: 50.0);
        expect(result, isA<Uint8List>());
        expect(result.isNotEmpty, isTrue);
      });

      test('should throw exception for invalid image', () {
        expect(
          () => imageProcessor.waveletDenoise(invalidImage),
          throwsException,
        );
      });
    });

    group('Compress', () {
      test('should throw ArgumentError for empty image', () async {
        expect(
          () => imageProcessor.compress(Uint8List(0), 85),
          throwsArgumentError,
        );
      });

      test('should compress image with quality', () async {
        final result = await imageProcessor.compress(testImage, 70);
        expect(result, isA<Uint8List>());
        expect(result.isNotEmpty, isTrue);
      });

      test('should throw exception for invalid image', () async {
        expect(
          () => imageProcessor.compress(invalidImage, 85),
          throwsException,
        );
      });
    });

    group('GetImageSize', () {
      test('should throw ArgumentError for empty image', () {
        expect(
          () => imageProcessor.getImageSize(Uint8List(0)),
          throwsArgumentError,
        );
      });

      test('should return Size with width and height', () {
        final size = imageProcessor.getImageSize(testImage);
        expect(size, isA<Size>());
        expect(size.width, greaterThan(0));
        expect(size.height, greaterThan(0));
      });

      test('should throw ArgumentError for invalid image', () {
        expect(
          () => imageProcessor.getImageSize(invalidImage),
          throwsArgumentError,
        );
      });
    });

    group('Optimize', () {
      test('should throw ArgumentError for empty image', () async {
        expect(
          () => imageProcessor.optimize(Uint8List(0)),
          throwsArgumentError,
        );
      });

      test('should return ProcessedImageData', () async {
        final result = await imageProcessor.optimize(testImage);
        expect(result, isA<ProcessedImageData>());
        expect(result.imageData, isA<Uint8List>());
        expect(result.width, greaterThan(0));
        expect(result.height, greaterThan(0));
        expect(result.originalSize, greaterThan(0));
        expect(result.compressedSize, greaterThan(0));
        expect(result.processedAt, isNotNull);
      });

      test('should include stepsApplied', () async {
        final result = await imageProcessor.optimize(testImage);
        expect(result.stepsApplied, isA<List<ImageProcessStep>>());
      });

      test('should throw ArgumentError for invalid image', () async {
        expect(
          () => imageProcessor.optimize(invalidImage),
          throwsArgumentError,
        );
      });
    });

    group('GetProcessedImageData', () {
      test('should return ProcessedImageData', () {
        final result = imageProcessor.getProcessedImageData(testImage);
        expect(result, isNotNull);
        expect(result, isA<ProcessedImageData>());
        expect(result!.imageData, equals(testImage));
        expect(result!.stepsApplied, isEmpty);
      });

      test('should include timestamp', () {
        final result = imageProcessor.getProcessedImageData(testImage);
        expect(result!.processedAt, isNotNull);
      });

      test('should set width and height to 0 for simple data', () {
        final result = imageProcessor.getProcessedImageData(testImage);
        expect(result!.width, equals(0));
        expect(result!.height, equals(0));
      });
    });

    group('ProcessVideoFrames', () {
      test('should process video frame stream', () async {
        final frames = Stream.fromIterable([testImage, testImage, testImage]);
        final results = await imageProcessor.processVideoFrames(frames);

        expect(results, hasLength(3));
        expect(results.every((r) => r.imageData.isNotEmpty), isTrue);
      });

      test('should handle empty stream', () async {
        final frames = Stream<Uint8List>.empty();
        final results = await imageProcessor.processVideoFrames(frames);

        expect(results, isEmpty);
      });
    });
  });
}
