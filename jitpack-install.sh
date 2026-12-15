#!/bin/bash
set -euo pipefail

VERSION="${VERSION:?}"
SAFE_VERSION="$VERSION"
case "$SAFE_VERSION" in
	[0-9]*) SAFE_VERSION="v$SAFE_VERSION" ;;
esac

(cd sbt-java-module-info && ./sbt -batch publishLocal)
./sbt -batch clean \
	"set version := \"$SAFE_VERSION\"" \
	package
mvn --batch-mode install:install-file \
	-Dfile="target/zstd-jni-$SAFE_VERSION.jar" \
	-DgroupId="${GROUP:-com.github.WinterAlexander}" \
	-DartifactId="${ARTIFACT:-zstd-jni}" \
	-Dversion="$VERSION" \
	-Dpackaging=jar
