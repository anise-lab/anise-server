#!/bin/bash

set -euo pipefail

CONFIG="/boot/firmware/config.txt"

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <RTC-name>" >&2
    echo "Example: $0 ds3231" >&2
    exit 1
fi

RTC_NAME="$1"
RTC_LINE="dtoverlay=i2c-rtc,$RTC_NAME"
RTC_COMMENT="# RTC $RTC_NAME"

# Reject characters that could create an invalid or injected configuration.
if [[ ! "$RTC_NAME" =~ ^[A-Za-z0-9._+-]+$ ]]; then
    echo "Error: invalid RTC name: $RTC_NAME" >&2
    exit 1
fi

# Restart with root privileges if necessary.
if [[ $EUID -ne 0 ]]; then
    exec sudo -- "$0" "$@"
fi

if [[ ! -f "$CONFIG" ]]; then
    echo "Error: $CONFIG does not exist." >&2
    exit 1
fi

# Check whether this RTC overlay is already configured.
if grep -Eq "^[[:space:]]*dtoverlay=i2c-rtc,${RTC_NAME}[[:space:]]*$" "$CONFIG"; then
    echo "RTC $RTC_NAME is already configured."
    exit 0
fi

if ! grep -Eq '^[[:space:]]*\[all\][[:space:]]*$' "$CONFIG"; then
    echo "Error: no [all] section was found in $CONFIG." >&2
    exit 1
fi

TEMP_FILE=$(mktemp)
trap 'rm -f "$TEMP_FILE"' EXIT

awk \
    -v rtc_comment="$RTC_COMMENT" \
    -v rtc_line="$RTC_LINE" '
    {
        lines[NR] = $0

        if ($0 ~ /^[[:space:]]*\[all\][[:space:]]*$/) {
            last_all = NR
        }
    }

    END {
        insertion_point = NR + 1

        # Find the next section after the final [all] section.
        for (i = last_all + 1; i <= NR; i++) {
            if (lines[i] ~ /^[[:space:]]*\[[^]]+\][[:space:]]*$/) {
                insertion_point = i
                break
            }
        }

        for (i = 1; i <= NR; i++) {
            if (i == insertion_point) {
                print rtc_comment
                print rtc_line
            }

            print lines[i]
        }

        # The final [all] section extends to the end of the file.
        if (insertion_point == NR + 1) {
            print rtc_comment
            print rtc_line
        }
    }
' "$CONFIG" > "$TEMP_FILE"

# Create a backup before modifying the configuration.
cp --preserve=mode,ownership "$CONFIG" "${CONFIG}.rtc-backup"

# Replace the contents while retaining the existing file's metadata.
cp --preserve=mode,ownership "$TEMP_FILE" "$CONFIG"

echo "Added the following configuration under [all]:"
echo "$RTC_COMMENT"
echo "$RTC_LINE"
echo
echo "Backup created at ${CONFIG}.rtc-backup"
echo "Reboot for the change to take effect."
