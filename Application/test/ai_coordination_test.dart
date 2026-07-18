import 'package:flutter_test/flutter_test.dart';
import 'package:wheelsy_version1_app/Core/services/ai_coordinator_service.dart';
import 'package:wheelsy_version1_app/Features/vision_detection/data/vision_detection_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AiCoordinatorService coordinator;

  setUp(() {
    coordinator = AiCoordinatorService();
    // Clear out any old state to avoid leakage across singleton instances
    coordinator.clearVoiceCommand();
    coordinator.onVisionDetections(ObstacleResult.empty());
  });

  group('AiCoordinatorService Decision Logic Tests', () {
    test('Standard Voice Command mapping without obstacles', () {
      coordinator.onVoiceCommand('F');
      expect(coordinator.lastSentCommand, equals('F'));
      expect(coordinator.latestVoiceCommand, equals('F'));

      coordinator.onVoiceCommand('B');
      expect(coordinator.lastSentCommand, equals('B'));

      coordinator.onVoiceCommand('S');
      expect(coordinator.lastSentCommand, equals('S'));
    });

    test('Stop command bypasses all deduplication/checks', () {
      // Send Stop
      coordinator.onVoiceCommand('S');
      expect(coordinator.lastSentCommand, equals('S'));

      // Send Stop again immediately (should NOT be deduplicated because S is safety-critical)
      coordinator.onVoiceCommand('S');
      expect(coordinator.lastSentCommand, equals('S'));
    });

    group('Obstacle Priority and Decision overrides', () {
      test('Forward + centre obstacle overrides to Stop', () {
        // 1. Voice command says Forward
        coordinator.onVoiceCommand('F');
        expect(coordinator.lastSentCommand, equals('F'));

        // 2. Vision detects center obstacle
        coordinator.onVisionDetections(const ObstacleResult(
          detected: true,
          zone: 'center',
          labels: ['obstacle'],
          objects: ['obstacle'],
        ));

        // Command must override to Stop
        expect(coordinator.lastSentCommand, equals('S'));
        expect(coordinator.obstacleDetected, isTrue);
      });

      test('Left + left obstacle overrides to Stop', () {
        // 1. Voice command says Left
        coordinator.onVoiceCommand('L');
        expect(coordinator.lastSentCommand, equals('L'));

        // 2. Vision detects left obstacle
        coordinator.onVisionDetections(const ObstacleResult(
          detected: true,
          zone: 'left',
          labels: ['obstacle'],
          objects: ['obstacle'],
        ));

        // Command must override to Stop
        expect(coordinator.lastSentCommand, equals('S'));
      });

      test('Right + right obstacle overrides to Stop', () {
        // 1. Voice command says Right
        coordinator.onVoiceCommand('R');
        expect(coordinator.lastSentCommand, equals('R'));

        // 2. Vision detects right obstacle
        coordinator.onVisionDetections(const ObstacleResult(
          detected: true,
          zone: 'right',
          labels: ['obstacle'],
          objects: ['obstacle'],
        ));

        // Command must override to Stop
        expect(coordinator.lastSentCommand, equals('S'));
      });

      test('Forward + Left obstacle allows Forward command (only center blocks forward)', () {
        coordinator.onVoiceCommand('F');
        expect(coordinator.lastSentCommand, equals('F'));

        coordinator.onVisionDetections(const ObstacleResult(
          detected: true,
          zone: 'left',
          labels: ['obstacle'],
          objects: ['obstacle'],
        ));

        // Left obstacle does not block Forward command, it stays Forward
        expect(coordinator.lastSentCommand, equals('F'));
      });
    });

    test('Clear voice command (mic off) stays stopped unless obstacle blocks', () {
      coordinator.onVoiceCommand('F');
      expect(coordinator.lastSentCommand, equals('F'));

      coordinator.clearVoiceCommand();
      expect(coordinator.lastSentCommand, equals('S'));
      expect(coordinator.latestVoiceCommand, isNull);
    });
  });
}
