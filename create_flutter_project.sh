#!/bin/bash

# Flutter Project Generator with Custom Structure
# Usage: ./create_flutter_project.sh <project_name>

PROJECT_NAME=$1

if [ -z "$PROJECT_NAME" ]; then
    echo "Error: Project name is required"
    echo "Usage: ./create_flutter_project.sh <project_name>"
    exit 1
fi

echo "🚀 Creating Flutter project: $PROJECT_NAME"

# Create Flutter project
flutter create "$PROJECT_NAME"

if [ $? -ne 0 ]; then
    echo "❌ Failed to create Flutter project"
    exit 1
fi

cd "$PROJECT_NAME" || exit

echo "📁 Setting up project structure..."

# Create directory structure
mkdir -p lib/{core,features,shared}
mkdir -p lib/core/{constants,theme,utils,routes}
mkdir -p lib/features/{auth,home,profile}
mkdir -p lib/features/auth/{data,domain,presentation}
mkdir -p lib/features/auth/presentation/{pages,widgets,bloc}
mkdir -p lib/features/home/{data,domain,presentation}
mkdir -p lib/features/home/presentation/{pages,widgets,bloc}
mkdir -p lib/features/profile/{data,domain,presentation}
mkdir -p lib/features/profile/presentation/{pages,widgets}
mkdir -p lib/shared/{widgets,models,services}
mkdir -p assets/{images,icons,fonts}

# Fix Android directory permissions (CRITICAL FIX)
echo "🔧 Fixing Android build configuration..."
if [ -d "android" ]; then
    chmod -R 755 android
    mkdir -p android/app/src/main/java/io/flutter/plugins
    chmod -R 755 android/app/src/main/java
fi

# Fix iOS directory permissions if exists
if [ -d "ios" ]; then
    chmod -R 755 ios
fi

# Create main.dart
cat > lib/main.dart << 'EOF'
import 'package:flutter/material.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter App',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}
EOF

# Create app_theme.dart
cat > lib/core/theme/app_theme.dart << 'EOF'
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primarySwatch: Colors.blue,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      primarySwatch: Colors.blue,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.grey[900],
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
EOF

# Create app_routes.dart
cat > lib/core/routes/app_routes.dart << 'EOF'
import 'package:flutter/material.dart';
import '../../features/home/presentation/pages/home_page.dart';

class AppRoutes {
  static const String home = '/';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
EOF

# Create app_constants.dart
cat > lib/core/constants/app_constants.dart << 'EOF'
class AppConstants {
  static const String appName = 'Flutter App';
  static const String apiBaseUrl = 'https://api.example.com';

  // Add your constants here
}
EOF

# Create home_page.dart
cat > lib/features/home/presentation/pages/home_page.dart << 'EOF'
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome to Flutter!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Get Started'),
            ),
          ],
        ),
      ),
    );
  }
}
EOF

# Create README for project structure
cat > PROJECT_STRUCTURE.md << 'EOF'
# Project Structure

```
lib/
├── core/
│   ├── constants/      # App-wide constants
│   ├── theme/          # Theme configuration
│   ├── utils/          # Utility functions
│   └── routes/         # Navigation routes
├── features/           # Feature-based modules
│   ├── auth/
│   │   ├── data/       # Data sources, repositories
│   │   ├── domain/     # Entities, use cases
│   │   └── presentation/  # UI, state management
│   ├── home/
│   └── profile/
└── shared/
    ├── widgets/        # Reusable widgets
    ├── models/         # Shared data models
    └── services/       # Shared services

assets/
├── images/
├── icons/
└── fonts/
```

## Architecture
This project follows Clean Architecture with feature-based organization:
- **Data Layer**: API calls, local storage, repositories
- **Domain Layer**: Business logic, entities, use cases
- **Presentation Layer**: UI, state management (BLoC/Provider/Riverpod)

## Adding New Features
1. Create feature folder in `lib/features/`
2. Add data, domain, and presentation layers
3. Register routes in `app_routes.dart`
EOF

# Update pubspec.yaml with assets
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    sed -i '' '/flutter:/a\
\  assets:\
\    - assets/images/\
\    - assets/icons/\
\    - assets/fonts/\
' pubspec.yaml
else
    # Linux
    sed -i '/flutter:/a\  assets:\n    - assets/images/\n    - assets/icons/\n    - assets/fonts/' pubspec.yaml
fi

# Clean and get dependencies
echo "📦 Getting dependencies..."
flutter clean
flutter pub get

# Verify build files are generated (CRITICAL FIX)
if [ ! -d "android/app/src/main/java/io/flutter/plugins" ]; then
    echo "🔨 Regenerating build files..."
    flutter pub get
    flutter build apk --debug || true
fi

echo ""
echo "✅ Project structure created successfully!"
echo ""
echo "📋 Next steps:"
echo "1. cd $PROJECT_NAME"
echo "2. flutter clean (if you encounter build issues)"
echo "3. flutter pub get"
echo "4. flutter run"
echo ""
echo "📖 Check PROJECT_STRUCTURE.md for details about the architecture"
echo ""
echo "💡 Tip: If you get build errors, try:"
echo "   - flutter clean && flutter pub get"
echo "   - Delete android/build and ios/build folders"
echo "   - flutter build apk --debug (for Android)"