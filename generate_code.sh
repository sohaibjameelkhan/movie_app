#!/bin/bash

# Script to generate code for Movie App
# This generates JSON serialization and Floor database code

echo "Installing dependencies..."
flutter pub get

echo "Generating code..."
flutter pub run build_runner build --delete-conflicting-outputs

echo "Code generation complete!"
