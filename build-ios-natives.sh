#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT/src/main/native"
OUT="$ROOT/src/main/resources/META-INF/robovm/ios/natives"
JAVA_HOME="${JAVA_HOME:-$(/usr/libexec/java_home -v 17)}"

rm -rf "$OUT"
mkdir -p "$OUT"

build() {
	local sdk="$1"
	local arch="$2"
	local platform="$3"
	local minVersion="$4"
	local dir="$OUT/$platform"
	local sysroot
	sysroot="$(xcrun --sdk "$sdk" --show-sdk-path)"
	mkdir -p "$dir/obj"

	local includes=(
		-I"$SRC"
		-I"$SRC/common"
		-I"$SRC/compress"
		-I"$SRC/decompress"
		-I"$SRC/dictBuilder"
		-I"$JAVA_HOME/include"
		-I"$JAVA_HOME/include/darwin"
	)

	local i=0
	local source
	while IFS= read -r -d '' source; do
		i=$((i + 1))
		local object="$dir/obj/$(printf '%03d' "$i")_$(basename "$source" .c).o"
		xcrun --sdk "$sdk" clang -arch "$arch" -isysroot "$sysroot" "$minVersion" \
			-O2 -fPIC -pthread -DZSTD_MULTITHREAD=1 "${includes[@]}" \
			-c "$source" -o "$object"
	done < <(find "$SRC" -name '*.c' ! -name 'ffm_zstd.c' -print0)

	if [[ "$arch" == "x86_64" ]]; then
		while IFS= read -r -d '' source; do
			i=$((i + 1))
			local object="$dir/obj/$(printf '%03d' "$i")_$(basename "$source").o"
			xcrun --sdk "$sdk" clang -arch "$arch" -isysroot "$sysroot" "$minVersion" \
				-O2 -fPIC -pthread -DZSTD_MULTITHREAD=1 "${includes[@]}" \
				-c "$source" -o "$object"
		done < <(find "$SRC" -name '*.S' -print0)
	fi

	/usr/bin/libtool -static -o "$dir/libzstd-jni.a" "$dir"/obj/*.o
	xcrun strip -S "$dir/libzstd-jni.a"
	rm -rf "$dir/obj"
}

build iphoneos arm64 ios-arm64 "-miphoneos-version-min=13.0"
build iphonesimulator arm64 ios-simulator-arm64 "-mios-simulator-version-min=13.0"
build iphonesimulator x86_64 ios-simulator-x86_64 "-mios-simulator-version-min=13.0"
