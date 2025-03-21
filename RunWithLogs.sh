#!/bin/bash

# Script to build and run DoomWrangler with full debug logging

# Set up colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Building DoomWrangler app...${NC}"
xcodebuild -project DoomWrangler.xcodeproj -scheme DoomWrangler -configuration Debug build

if [ $? -ne 0 ]; then
    echo -e "${RED}Build failed! Fix errors and try again.${NC}"
    exit 1
fi

echo -e "${GREEN}Starting iOS Simulator...${NC}"
# Start simulator if not already running
open -a Simulator

# Wait for simulator to boot
echo -e "${YELLOW}Waiting for simulator to boot...${NC}"
sleep 5

echo -e "${GREEN}Installing app to simulator...${NC}"
xcrun simctl install booted build/Debug-iphonesimulator/DoomWrangler.app

if [ $? -ne 0 ]; then
    echo -e "${RED}Failed to install app to simulator!${NC}"
    exit 1
fi

echo -e "${GREEN}Starting log stream...${NC}"
echo -e "${YELLOW}App logs will appear below. Press Ctrl+C to stop logging.${NC}"

# Start the log stream in the background
xcrun simctl spawn booted log stream --level debug --predicate 'subsystem contains "com.app.DoomWrangler"' &
LOG_PID=$!

# Launch the app
echo -e "${GREEN}Launching DoomWrangler...${NC}"
xcrun simctl launch booted com.app.DoomWrangler

# Wait for user to press Ctrl+C
trap "kill $LOG_PID; echo -e '${GREEN}Stopped logging.${NC}'" INT
wait $LOG_PID 