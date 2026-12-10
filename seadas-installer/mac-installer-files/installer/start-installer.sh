#!/bin/sh
# Starts the SeaDAS installer in "Install SeaDAS.app" (Contents/Resources/start-installer.sh),
# run by its native launcher. The installer runs on the Java inside the SeaDAS.app it installs,
# Contents/Helpers/SeaDAS.app, and is told where that app is through SEADAS_APP_SOURCE, and
# where its install script is through SEADAS_INSTALL_SCRIPT.
# Its output goes to ~/Library/Logs/SeaDAS/installer.log.

contents=$(cd "$(dirname "$0")/.." && pwd)
app="$contents/Helpers/SeaDAS.app"
java="$app/Contents/runtime/Contents/Home/bin/java"

logdir="$HOME/Library/Logs/SeaDAS"
mkdir -p "$logdir" 2>/dev/null
log="$logdir/installer.log"
echo "=== $(date): $contents" >> "$log" 2>/dev/null

if [ ! -x "$java" ] || [ ! -f "$contents/Resources/install-seadas-app.sh" ]; then
    echo "no Java at $java, or no install-seadas-app.sh" >> "$log"
    osascript -e 'display alert "The SeaDAS installer is incomplete." message "Download the SeaDAS installer again." as critical' >/dev/null 2>&1
    exit 1
fi

# The install script writes the installed SeaDAS.app's path to SEADAS_REVEAL_FILE; it's shown
# in Finder once the installer has quit, not while its last pages are still open.
reveal=$(mktemp "${TMPDIR:-/tmp}/seadas-reveal.XXXXXX" 2>/dev/null) || reveal=
SEADAS_APP_SOURCE="$app"
SEADAS_INSTALL_SCRIPT="$contents/Resources/install-seadas-app.sh"
SEADAS_REVEAL_FILE="$reveal"
export SEADAS_APP_SOURCE SEADAS_INSTALL_SCRIPT SEADAS_REVEAL_FILE
"$java" -Xdock:name="Install SeaDAS" -Xdock:icon="$contents/Resources/SeaDAS.icns" \
    -jar "$contents/Resources/seadas-installer.jar" "$@" >> "$log" 2>&1
status=$?
if [ -n "$reveal" ]; then
    installed=$(cat "$reveal" 2>/dev/null)
    rm -f "$reveal"
    [ -n "$installed" ] && [ -d "$installed" ] && open -R "$installed" >/dev/null 2>&1
fi
exit $status
