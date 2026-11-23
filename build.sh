#!/bin/bash
# Compile le jar exécutable de Aplimath dans target/
cd "$(dirname "$0")"
echo "Compilation du jar..."
mvn clean package -DskipTests
