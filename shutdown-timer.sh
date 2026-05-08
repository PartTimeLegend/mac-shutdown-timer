#!/bin/bash

# Shutdown Timer Script for macOS
# Schedules a shutdown at a specific time (24-hour format)
# Usage: ./shutdown-timer.sh HH:MM [--no-reopen]

# Check if time argument is provided
if [ $# -eq 0 ]; then
    echo "Usage: $0 HH:MM [--no-reopen]"
    echo "Example: $0 23:30"
    echo "Example: $0 23:30 --no-reopen (prevents apps from reopening on startup)"
    exit 1
fi

# Get the shutdown time
SHUTDOWN_TIME=$1
NO_REOPEN=false

# Check for --no-reopen flag
if [ $# -ge 2 ] && [ "$2" == "--no-reopen" ]; then
    NO_REOPEN=true
fi

# Validate time format (HH:MM)
if ! [[ $SHUTDOWN_TIME =~ ^([0-1][0-9]|2[0-3]):[0-5][0-9]$ ]]; then
    echo "Error: Invalid time format. Please use HH:MM (24-hour format)"
    echo "Example: 23:30 or 09:15"
    exit 1
fi

# Get current time and target time in seconds since midnight
CURRENT_HOUR=$(date +%H)
CURRENT_MINUTE=$(date +%M)
TARGET_HOUR=$(echo $SHUTDOWN_TIME | cut -d: -f1)
TARGET_MINUTE=$(echo $SHUTDOWN_TIME | cut -d: -f2)

CURRENT_SECONDS=$((10#$CURRENT_HOUR * 3600 + 10#$CURRENT_MINUTE * 60))
TARGET_SECONDS=$((10#$TARGET_HOUR * 3600 + 10#$TARGET_MINUTE * 60))

# Calculate time difference
if [ $TARGET_SECONDS -gt $CURRENT_SECONDS ]; then
    DIFF_SECONDS=$((TARGET_SECONDS - CURRENT_SECONDS))
else
    # If target time is in the past today, assume it's for tomorrow
    DIFF_SECONDS=$((86400 - CURRENT_SECONDS + TARGET_SECONDS))
fi

# Convert to minutes (rounded up)
DIFF_MINUTES=$(( (DIFF_SECONDS + 59) / 60 ))

# Display information
echo "Current time: $(date +%H:%M)"
echo "Shutdown scheduled for: $SHUTDOWN_TIME"
echo "Time until shutdown: $(($DIFF_MINUTES / 60))h $(($DIFF_MINUTES % 60))m"

if [ "$NO_REOPEN" = true ]; then
    echo "Apps will NOT reopen on next startup"
    # Disable app reopening temporarily
    defaults write com.apple.loginwindow TALLogoutSavesState -bool false
else
    echo "Apps will reopen on next startup (use --no-reopen to prevent this)"
fi

# Schedule the shutdown
echo ""
echo "Scheduling shutdown..."
echo "You may be prompted for your password to authorize the shutdown."

# Use sudo shutdown with the calculated time in minutes
sudo shutdown -h +$DIFF_MINUTES

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ Shutdown successfully scheduled!"
    echo ""
    echo "To cancel the shutdown, run: sudo killall shutdown"
    
    if [ "$NO_REOPEN" = true ]; then
        echo ""
        echo "Note: If you cancel the shutdown, run this to re-enable app reopening:"
        echo "defaults write com.apple.loginwindow TALLogoutSavesState -bool true"
    fi
else
    echo ""
    echo "✗ Failed to schedule shutdown. Make sure you have the necessary permissions."
    
    # Restore the setting if it was changed
    if [ "$NO_REOPEN" = true ]; then
        defaults write com.apple.loginwindow TALLogoutSavesState -bool true
    fi
    exit 1
fi
