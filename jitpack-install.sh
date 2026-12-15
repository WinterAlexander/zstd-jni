#!/bin/bash
set -euo pipefail

VERSION="${VERSION:-1.6.0-2}"
case "$VERSION" in
	[0-9]*) VERSION="v$VERSION" ;;
esac

(cd sbt-java-module-info && ./sbt -batch publishLocal)
./sbt -batch clean \
	"set organization := \"${GROUP:-com.github.WinterAlexander}\"" \
	"set version := \"$VERSION\"" \
	publishM2
