# Shutdown Timer for macOS

A simple bash script to schedule a Mac shutdown at a specific time using 24-hour format.

## Features

- Schedule shutdown at a specific time (HH:MM format)
- Optional flag to prevent apps from reopening on next startup
- Automatic calculation of time until shutdown
- Easy cancellation with provided command

## Installation

1. Make the script executable:
```bash
chmod +x shutdown-timer.sh
```

## Usage

### Basic usage (with app reopening)
```bash
./shutdown-timer.sh 23:30
```

### Prevent apps from reopening on startup
```bash
./shutdown-timer.sh 23:30 --no-reopen
```

### Examples
```bash
# Shutdown at 11:30 PM
./shutdown-timer.sh 23:30

# Shutdown at 2:00 AM (prevents app reopening)
./shutdown-timer.sh 02:00 --no-reopen

# Shutdown at 9:15 AM
./shutdown-timer.sh 09:15
```

## Canceling a Scheduled Shutdown

If you need to cancel the shutdown before it happens:
```bash
sudo killall shutdown
```

If you used the `--no-reopen` flag and canceled, restore app reopening with:
```bash
defaults write com.apple.loginwindow TALLogoutSavesState -bool true
```

## Requirements

- macOS
- Administrator privileges (sudo access)

## Notes

- You'll be prompted for your password to authorize the shutdown
- If the specified time has already passed today, the script assumes you mean tomorrow
- The time is calculated based on your system's local time
