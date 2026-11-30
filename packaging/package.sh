#!/usr/bin/env bash
# Packages SpecForge for Linux, with its own Java runtime, so nothing else needs installing. Run it on Linux
# after building the jar:
#   (cd frontend && npm ci && npm run build) && (cd backend && mvn -B package)
#   packaging/package.sh 1.0.0
# Gives, in dist/:
#   SpecForge-<version>-linux-<arch>.tar.gz   (SpecForge/bin/SpecForge)
# and, with MAKE_JAR_ZIP=1, SpecForge-<version>-jar.zip: the jar and start-specforge.sh, for a computer with Java 21.
# Needs a JDK 21 (for jpackage) on the PATH or in JAVA_HOME.
set -euo pipefail

version="${1:?usage: packaging/package.sh <version, e.g. 1.0.0>}"
root="$(cd "$(dirname "$0")/.." && pwd)"
jar="$(ls "$root"/backend/target/spec-builder-backend-*.jar 2>/dev/null | grep -v -- '-plain' | head -1 || true)"
[ -n "$jar" ] || { echo "No backend jar: build it first (see the top of this script)." >&2; exit 1; }
jpackage="${JAVA_HOME:+$JAVA_HOME/bin/}jpackage"

[ "$(uname -s)" = Linux ] || { echo "This is the Linux edition of SpecForge: run this script on Linux." >&2; exit 1; }
case "$(uname -m)" in
  x86_64|amd64) arch=x64 ;;
  aarch64|arm64) arch=arm64 ;;
  *) arch="$(uname -m)" ;;
esac

work="$root/build/package"
out="$root/dist"
rm -rf "${work:?}" && mkdir -p "$work/input" "$out"
cp "$jar" "$work/input/specforge.jar"

# jpackage wants a plain version number: 1.0.0 from v1.0.0 or 1.0.0-rc1.
app_version="$(echo "$version" | sed -E 's/^v//; s/[^0-9.].*$//')"
[ -n "$app_version" ] || app_version=1.0.0

args=(--type app-image --name SpecForge --input "$work/input" --main-jar specforge.jar
      --app-version "$app_version" --vendor SpecForge
      --description "Design APIs and generate specs, code and diagrams"
      --java-options "-Dspring.profiles.active=desktop" --java-options "-Dfile.encoding=UTF-8"
      --dest "$work/image")
[ -f "$root/packaging/icons/specforge.png" ] && args+=(--icon "$root/packaging/icons/specforge.png")
"$jpackage" "${args[@]}"
cp "$root/packaging/README.txt" "$work/image/"

tarball="$out/SpecForge-$version-linux-$arch.tar.gz"
tar -C "$work/image" -czf "$tarball" SpecForge README.txt
echo "$tarball"

# The jar with start-specforge.sh, for a computer with Java 21.
if [ "${MAKE_JAR_ZIP:-}" = 1 ]; then
  jar_dir="$work/SpecForge-$version-jar"
  mkdir -p "$jar_dir"
  cp "$jar" "$jar_dir/specforge.jar"
  cp "$root/packaging/start-specforge.sh" "$root/packaging/README.txt" "$jar_dir/"
  chmod +x "$jar_dir/start-specforge.sh"
  jar_zip="$out/SpecForge-$version-jar.zip"
  rm -f "${jar_zip:?}"
  (cd "$work" && zip -qr "$jar_zip" "SpecForge-$version-jar")
  echo "$jar_zip"
fi
