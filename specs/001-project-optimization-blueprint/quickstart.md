# Developer Quick Start Guide

**Feature**: Project Optimization Blueprint (001-project-optimization-blueprint)
**Version**: 1.0.0
**Target Audience**: New developers joining the project
**Created**: 2026-01-10

---

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Environment Setup](#environment-setup)
3. [Project Installation](#project-installation)
4. [Development Workflow](#development-workflow)
5. [Architecture Overview](#architecture-overview)
6. [Common Tasks](#common-tasks)
7. [Testing](#testing)
8. [CI/CD Pipeline](#cicd-pipeline)
9. [Troubleshooting](#troubleshooting)
10. [Resources](#resources)

---

## Prerequisites

### Required Software

| Software | Version | Installation Link |
|----------|---------|------------------|
| Flutter SDK | 3.10.0+ | https://flutter.dev/docs/get-started/install |
| Dart SDK | 3.0.0+ | Included with Flutter |
| Git | 2.30+ | https://git-scm.com/downloads |
| Android Studio (for Android) | Latest | https://developer.android.com/studio |
| Xcode (for iOS, macOS only) | Latest | https://developer.apple.com/xcode/ |
| VS Code (recommended) | Latest | https://code.visualstudio.com/ |

### Recommended VS Code Extensions

- [Flutter](https://marketplace.visualstudio.com/items?itemName=Dart-Code.flutter)
- [Dart](https://marketplace.visualstudio.com/items?itemName=Dart-Code.dart-code)
- [Flutter Widget Snippets](https://marketplace.visualstudio.com/items?itemName=aleksileshchenko.flutterwidget-snippets)
- [pubspec assist](https://marketplace.visualstudio.com/items?itemName/jeroen-meijer.pubspec-assist)
- [GitLens](https://marketplace.visualstudio.com/items?itemName=eamodio.gitlens)

---

## Environment Setup

### Step 1: Clone the Repository

```bash
# Clone the repository
git clone <repository-url>
cd fucktt

# Verify you're on the correct branch
git branch
# Should show: * 001-project-optimization-blueprint
```

### Step 2: Install Flutter Dependencies

```bash
# Verify Flutter installation
flutter doctor -v

# Install Flutter dependencies
flutter pub get

# Generate code (for freezed, json_serializable, etc.)
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### Step 3: Configure Environment Variables

Create a `.env` file in the project root:

```bash
# Environment
APP_ENV=development

# AI Services (Optional - for testing)
OPENAI_API_KEY=your_key_here
DEEPSEEK_API_KEY=your_key_here

# Sentry (Optional - for error reporting)
SENTRY_DSN=your_sentry_dsn_here
SENTRY_ENVIRONMENT=development
```

### Step 4: Verify Setup

```bash
# Run the app
flutter run

# Run tests
flutter test

# Check code quality
flutter analyze
```

---

## Project Installation

### First-Time Setup (15-30 minutes)

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate code (2-3 minutes)
flutter packages pub run build_runner build --delete-conflicting-outputs

# 3. Verify code generation
flutter pub run build_runner build --delete-conflicting-outputs

# 4. Run tests
flutter test

# 5. Run the app
flutter run
```

### Troubleshooting Common Setup Issues

**Issue**: `build_runner build` fails
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter packages pub run build_runner build --delete-conflicting-outputs
```

**Issue**: Flutter doctor shows errors
```bash
# Run flutter doctor with verbose output
flutter doctor -v

# Follow the recommendations provided
```

**Issue**: Cannot run on Android
```bash
# Check connected devices
flutter devices

# Ensure Android SDK is installed and configured
flutter config --android-sdk <path-to-android-sdk>
```

---

## Development Workflow

### Git Workflow

```bash
# 1. Create a feature branch from the optimization branch
git checkout -b feature/your-feature-name 001-project-optimization-blueprint

# 2. Make your changes
# ... edit files ...

# 3. Stage and commit
git add .
git commit -m "feat: add your feature description"

# 4. Push to remote
git push origin feature/your-feature-name

# 5. Create a Pull Request
# Use GitHub UI to create PR
```

### Commit Message Convention

Follow [Conventional Commits](https://www.conventionalcommits.org/):

| Type | Description | Example |
|------|-------------|---------|
| `feat` | New feature | `feat: add image preprocessing pipeline` |
| `fix` | Bug fix | `fix: resolve memory leak in cache manager` |
| `docs` | Documentation | `docs: update API contract documentation` |
| `style` | Code style | `style: format code with dart format` |
| `refactor` | Code refactoring | `refactor: simplify provider base class` |
| `perf` | Performance improvement | `perf: optimize LRU cache eviction` |
| `test` | Test changes | `test: add unit tests for security service` |
| `chore` | Build process | `chore: update flutter version` |

### Code Review Process

1. **Before PR**:
   - Run `flutter analyze` - no errors
   - Run `flutter test` - all tests pass
   - Run `dart format .` - code formatted
   - Update documentation if needed

2. **After PR**:
   - CI/CD pipeline runs automatically
   - Address reviewer comments
   - Update PR based on feedback

---

## Architecture Overview

### Project Structure

```
fucktt/
├── lib/
│   ├── core/                    # Core architecture
│   │   ├── base/               # Base classes (ProviderBase)
│   │   ├── interfaces/         # Service interfaces (I* interfaces)
│   │   ├── constants/          # App constants
│   │   ├── errors/             # Custom exceptions
│   │   └── utils/              # Utility functions
│   │
│   ├── models/                  # Data models
│   │   ├── ai_provider_model.dart
│   │   ├── value_template_model.dart
│   │   └── ...
│   │
│   ├── services/                # Service implementations
│   │   ├── cache/               # Cache manager implementation
│   │   ├── security/           # Security service implementation
│   │   ├── logging/             # Logging service implementation
│   │   ├── monitoring/          # Performance monitoring
│   │   ├── audit/               # Audit logger
│   │   └── cicd/               # CI/CD pipeline
│   │
│   ├── providers/               # State management (Provider pattern)
│   │   ├── base/               # ProviderBase implementation
│   │   ├── app_provider.dart
│   │   ├── ai_provider.dart
│   │   └── ...
│   │
│   ├── widgets/                 # UI widgets
│   │   ├── atomic/             # Smallest widgets (buttons, inputs)
│   │   ├── molecular/          # Composite widgets (cards, forms)
│   │   └── organism/           # Complex widgets (pages)
│   │
│   ├── pages/                   # Screen pages
│   │   ├── home_page.dart
│   │   ├── values_config_page.dart
│   │   └── ...
│   │
│   └── main.dart               # App entry point
│
├── test/                       # Tests
│   ├── unit/                   # Unit tests
│   ├── widget/                 # Widget tests
│   └── integration/             # Integration tests
│
├── specs/                      # Feature specifications
│   └── 001-project-optimization-blueprint/
│       ├── spec.md
│       ├── plan.md
│       ├── research.md
│       ├── data-model.md
│       └── contracts/
│
├── .github/                    # GitHub Actions
│   └── workflows/
│       ├── ci.yml
│       ├── test.yml
│       └── deploy.yml
│
├── android/                    # Android native code
├── ios/                        # iOS native code
├── pubspec.yaml                # Dependencies
├── analysis_options.yaml       # Linting rules
└── README.md                   # Project documentation
```

### Layer Architecture

```
┌─────────────────────────────────┐
│         UI Layer               │  (Widgets, Pages)
│  (Atomic/Molecular/Organism)   │
└─────────────────────────────────┘
              ↓
┌─────────────────────────────────┐
│      State Management          │  (Providers)
│   (ProviderBase<T>)           │
└─────────────────────────────────┘
              ↓
┌─────────────────────────────────┐
│      Business Logic           │  (Services)
│   (I* Interfaces)             │
└─────────────────────────────────┘
              ↓
┌─────────────────────────────────┐
│       Data Layer              │  (Models)
│   (Hive, Dio)                │
└─────────────────────────────────┘
              ↓
┌─────────────────────────────────┐
│    Infrastructure            │  (Cache, Security, Logging)
└─────────────────────────────────┘
```

### Key Design Patterns

| Pattern | Description | Where Used |
|---------|-------------|------------|
| **Provider** | State management | All providers in `lib/providers/` |
| **Repository** | Data access abstraction | Service layer |
| **Dependency Injection** | Inversion of Control | `get_it` service locator |
| **Factory** | Object creation | CacheManager, ImageProcessor |
| **Strategy** | Algorithm selection | CompressionFormat, EncryptionMethod |
| **Observer** | Event notification | Streams, ChangeNotifier |

---

## Common Tasks

### Adding a New Provider

```dart
// 1. Create provider in lib/providers/
class MyFeatureProvider extends ProviderBase<MyFeatureState> {
  final IMyService _service;

  MyFeatureProvider(this._service);

  @override
  String get id => 'my_feature_provider';

  @override
  Future<void> fetchData() async {
    try {
      setLoading(true);
      clearError();

      final data = await _service.getData();
      updateData(data);
    } catch (e) {
      setError(e.toString());
    } finally {
      setLoading(false);
    }
  }
}

// 2. Register in lib/core/di/service_locator.dart
GetIt.I.registerFactory(
  () => MyFeatureProvider(GetIt.I<IMyService>()),
);

// 3. Provide in UI
Consumer<MyFeatureProvider>(
  builder: (context, provider, child) {
    if (provider.isLoading) {
      return CircularProgressIndicator();
    }
    if (provider.error != null) {
      return Text('Error: ${provider.error}');
    }
    return MyWidget(data: provider.data);
  },
);
```

### Adding a New Service

```dart
// 1. Define interface in lib/core/interfaces/
abstract class IMyService {
  Future<MyData> getData();
}

// 2. Implement in lib/services/
class MyService implements IMyService {
  final IStructuredLogger _logger;

  MyService(this._logger);

  @override
  Future<MyData> getData() async {
    _logger.info('Fetching data...');

    try {
      // Implementation
      final data = await _fetchFromAPI();
      return data;
    } catch (e) {
      _logger.error('Failed to fetch data', error: e);
      rethrow;
    }
  }
}

// 3. Register in lib/core/di/service_locator.dart
GetIt.I.registerLazySingleton<IMyService>(
  () => MyService(GetIt.I<IStructuredLogger>()),
);
```

### Adding a New Model

```dart
// 1. Create model in lib/models/
@JsonSerializable()
class MyModel {
  final String id;
  final String name;
  final DateTime createdAt;

  MyModel({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  factory MyModel.fromJson(Map<String, dynamic> json) =>
      _$MyModelFromJson(json);

  Map<String, dynamic> toJson() => _$MyModelToJson(this);

  MyModel copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
  }) {
    return MyModel(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// 2. Run code generation
flutter packages pub run build_runner build
```

### Using the Cache Manager

```dart
class MyService {
  final ICacheManager _cache;

  MyService(this._cache);

  Future<MyData> getData(String key) async {
    // Try to get from cache
    final cached = _cache.get<MyData>(key);
    if (cached != null) {
      return cached;
    }

    // Fetch from source
    final data = await _fetchFromAPI();

    // Store in cache
    await _cache.put(key, data, ttl: Duration(hours: 1));

    return data;
  }
}
```

### Using the Security Service

```dart
class MyService {
  final ISecurityService _security;

  MyService(this._security);

  Future<void> storeSecret(String secret) async {
    // Encrypt secret
    final encrypted = _security.encrypt(secret);

    // Store encrypted data
    await _saveToStorage(encrypted);
  }

  Future<String> retrieveSecret() async {
    // Get encrypted data
    final encrypted = await _loadFromStorage();

    // Decrypt
    final decrypted = _security.decrypt(encrypted);

    return decrypted;
  }
}
```

### Using the Audit Logger

```dart
class MyService {
  final IAuditLogger _audit;

  MyService(this._audit);

  Future<void> performAction(String userId, String action) async {
    try {
      // Perform action
      await _executeAction();

      // Log success
      await _audit.logEvent(AuditEvent(
        id: UUID.v4(),
        timestamp: DateTime.now(),
        eventType: AuditEventType.dataModification,
        userId: userId,
        action: action,
        status: AuditEventStatus.success,
      ));
    } catch (e) {
      // Log failure
      await _audit.logEvent(AuditEvent(
        id: UUID.v4(),
        timestamp: DateTime.now(),
        eventType: AuditEventType.dataModification,
        userId: userId,
        action: action,
        status: AuditEventStatus.failure,
        errorMessage: e.toString(),
      ));

      rethrow;
    }
  }
}
```

---

## Testing

### Running Tests

```bash
# Run all tests
flutter test

# Run only unit tests
flutter test test/unit/

# Run only widget tests
flutter test test/widget/

# Run with coverage
flutter test --coverage

# Generate coverage report (requires lcov)
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### Writing Unit Tests

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:my_app/services/my_service.dart';

@GenerateMocks([IMyService])
import 'my_service_test.mocks.dart';

void main() {
  late MyService sut;
  late MockIMyService mockService;

  setUp(() {
    mockService = MockIMyService();
    sut = MyService(mockService);
  });

  group('MyService', () {
    test('should return data when service succeeds', () async {
      // Arrange
      final expectedData = MyData(id: '1', name: 'Test');
      when(mockService.getData()).thenAnswer((_) async => expectedData);

      // Act
      final result = await sut.getData();

      // Assert
      expect(result, equals(expectedData));
      verify(mockService.getData()).called(1);
    });

    test('should throw error when service fails', () async {
      // Arrange
      when(mockService.getData()).thenThrow(Exception('Service error'));

      // Act & Assert
      expect(() => sut.getData(), throwsException);
    });
  });
}
```

### Writing Widget Tests

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/widgets/my_widget.dart';

void main() {
  group('MyWidget', () {
    testWidgets('should display title', (tester) async {
      // Arrange
      const title = 'Test Title';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: MyWidget(title: title),
        ),
      );

      // Assert
      expect(find.text(title), findsOneWidget);
    });

    testWidgets('should show loading state', (tester) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: MyWidget(title: 'Test', isLoading: true),
        ),
      );

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
```

### Writing Integration Tests

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:my_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End Tests', () {
    testWidgets('full user flow', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to page
      await tester.tap(find.text('My Page'));
      await tester.pumpAndSettle();

      // Enter data
      await tester.enterText(find.byKey(Key('input')), 'test');
      await tester.pumpAndSettle();

      // Submit
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      // Verify result
      expect(find.text('Success'), findsOneWidget);
    });
  });
}
```

---

## CI/CD Pipeline

### Pipeline Overview

The project uses GitHub Actions for CI/CD:

1. **CI Pipeline** - Runs on every pull request
   - Code linting (`flutter analyze`)
   - Formatting check (`dart format --output=none --set-exit-if-changed .`)
   - Unit tests (`flutter test`)
   - Widget tests (`flutter test`)
   - Coverage report (`flutter test --coverage`)

2. **Test Pipeline** - Runs on push to main branch
   - Integration tests
   - Performance benchmarks
   - Security scanning

3. **Deploy Pipeline** - Runs on release tags
   - Build APK
   - Build IPA
   - Deploy to stores

### Triggering CI/CD

```bash
# CI runs automatically on PR
git push origin feature/my-feature

# Test pipeline runs on push to main
git push origin main

# Deploy pipeline runs on tags
git tag v2.0.0
git push origin v2.0.0
```

### Checking Pipeline Status

```bash
# Using GitHub CLI
gh run list

# View specific run
gh run view <run-id>

# View logs
gh run view <run-id> --log
```

---

## Troubleshooting

### Common Issues

**Issue**: `flutter pub get` fails
```bash
# Clean and retry
flutter clean
flutter pub cache repair
flutter pub get
```

**Issue**: `build_runner` doesn't generate code
```bash
# Clean build
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

**Issue**: Tests fail on CI but pass locally
```bash
# Run with same configuration as CI
flutter test --coverage

# Check platform differences
flutter devices

# Update dependencies
flutter pub upgrade
```

**Issue**: Performance degradation
```bash
# Check performance monitor
flutter run --profile

# Use DevTools
flutter pub global activate devtools
flutter pub global run devtools
```

**Issue**: Cache not working
```bash
# Clear cache
await cacheManager.clear();

# Check cache stats
final stats = cacheManager.getStats();
print(stats);
```

### Getting Help

1. **Check Documentation**:
   - [Flutter Documentation](https://flutter.dev/docs)
   - [Dart Documentation](https://dart.dev/guides)
   - [Provider Package](https://pub.dev/packages/provider)

2. **Search Issues**:
   - [GitHub Issues](https://github.com/flutter/flutter/issues)
   - [Stack Overflow](https://stackoverflow.com/questions/tagged/flutter)

3. **Ask in Team**:
   - Post question in team chat
   - Create an issue with the `question` label
   - Schedule a code review

---

## Resources

### Internal Resources

- [Project README](../README.md) - Project overview
- [Feature Spec](./spec.md) - Feature specification
- [Implementation Plan](./plan.md) - Implementation plan
- [Data Model](./data-model.md) - Data model definitions
- [API Contract](./contracts/api-contract.md) - Service interfaces
- [Research Notes](./research.md) - Technical research

### External Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Guide](https://dart.dev/guides)
- [Provider Package](https://pub.dev/packages/provider)
- [Hive Database](https://pub.dev/packages/hive)
- [Effective Dart](https://dart.dev/guides/language/effective-dart)

### Tools

- [DevTools](https://flutter.dev/docs/development/tools/devtools/overview)
- [Android Studio](https://developer.android.com/studio)
- [VS Code](https://code.visualstudio.com/)
- [Genymotion](https://www.genymotion.com/) - Android emulator

---

**Document Version**: 1.0.0
**Last Updated**: 2026-01-10
**Maintainer**: Development Team
**Questions?**: Open an issue or contact the team.
