#!/bin/bash
# Writes the reference output of the Java app for the models in native/Reference/corpus:
# for each model its save, a second save, the CSV and Open Exchange exports, and a picture
# and the bounds of every view (docs/specs/fnd/FND-02-reference-output-from-the-java-app.md).
#
#   scripts/reference.sh                  every model
#   scripts/reference.sh --model <name>   one model
#   scripts/reference.sh --check          only check that every model has its complete set of files

set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ARCHI=/Applications/Archi.app
VERSION=5.12.1
CORPUS="$ROOT/native/Reference/corpus"
REFERENCE="$ROOT/native/Reference/$VERSION"
WORK="$ROOT/.derived/reference"
HELPER="$ROOT/scripts/reference.py"

model="*"
case "${1:-}" in
    "") ;;
    --check) exec python3 "$HELPER" check "$CORPUS" "$REFERENCE" ;;
    --model)
        model="${2:-}"
        if [ ! -f "$CORPUS/$model.archimate" ]; then
            echo "There is no model '$model' in $CORPUS." >&2
            exit 1
        fi ;;
    *)
        echo "usage: scripts/reference.sh [--model <name> | --check]" >&2
        exit 1 ;;
esac

installed="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$ARCHI/Contents/Info.plist" 2>/dev/null || true)"
if [ "$installed" != "$VERSION" ]; then
    echo "Archi $VERSION is not installed at $ARCHI (found: ${installed:-nothing})." >&2
    exit 1
fi

# The Java app's own launch file points at ~/Library/Application Support/Archi. Ours gives it
# empty settings and configuration folders on every run, so every setting has its default.
rm -rf "$WORK"
mkdir -p "$WORK/settings"
plugins="$ARCHI/Contents/Eclipse/plugins"
cat > "$WORK/archi.ini" <<EOF
-startup
$(echo "$plugins"/org.eclipse.equinox.launcher_*.jar)
--launcher.library
$(echo "$plugins"/org.eclipse.equinox.launcher.cocoa.macosx.*)
-vm
$ARCHI/Contents/jre/lib/libjli.dylib
-eclipse.keyring
$WORK/settings/secure_storage
-vmargs
-Dosgi.requiredJavaVersion=21
-Dfile.encoding=UTF-8
-Declipse.p2.data.area=@config.dir/p2
-Ddata.location=$WORK/settings/data
-Dslf4j.internal.verbosity=ERROR
-Dorg.slf4j.simpleLogger.defaultLogLevel=off
--add-modules=ALL-SYSTEM
-Dosgi.instance.area=$WORK/settings/instance
-Dosgi.configuration.area=$WORK/settings/config
-Dorg.eclipse.equinox.p2.reconciler.dropins.directory=$WORK/settings/dropins
-XstartOnFirstThread
EOF

# The owner's own Archi settings are out of reach for the Java app we start.
cat > "$WORK/guard.sb" <<EOF
(version 1)
(allow default)
(deny file* (subpath "$HOME/Library/Application Support/Archi"))
EOF

# Runs the Java app's command line with the given options; gives up after five minutes.
# --launcher.suppressErrors keeps the launcher from showing a box when the Java app ends with an error.
archi() {
    local log="$1"
    shift
    perl -e 'alarm 300; exec @ARGV' \
        sandbox-exec -f "$WORK/guard.sb" "$ARCHI/Contents/MacOS/Archi" --launcher.ini "$WORK/archi.ini" \
        --launcher.suppressErrors -application com.archimatetool.commandline.app -consoleLog -nosplash "$@" \
        > "$log" 2>&1 < /dev/null
}

fail() {
    echo "$1 What the Java app printed is in $WORK." >&2
    exit 1
}

for file in "$CORPUS"/$model.archimate; do
    name="$(basename "$file" .archimate)"
    raw="$WORK/$name"
    mkdir -p "$raw"
    # A model the Java app refuses to load has no saved file; reference.py records its message.
    if archi "$raw/save.log" --abortOnException --loadModel "$file" --saveModel "$raw/saved.archimate"; then
        archi "$raw/resave.log" --abortOnException --loadModel "$raw/saved.archimate" \
            --saveModel "$raw/resaved.archimate" || fail "$name: the second save failed."
        # Without --abortOnException: an export that fails must not stop the others.
        archi "$raw/export.log" --loadModel "$file" --csv.export "$raw/csv" \
            --xmlexchange.export "$raw/exchange.xml" --html.createReport "$raw/report" \
            || fail "$name: the exports failed."
    fi
    python3 "$HELPER" collect "$file" "$raw" "$REFERENCE/$name" "$ROOT" || fail "$name: no reference files."
done

python3 "$HELPER" readme "$REFERENCE" "$VERSION" "$(sw_vers -productVersion)"
rm -rf "$WORK"
