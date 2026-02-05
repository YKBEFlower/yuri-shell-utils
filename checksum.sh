#!/bin/sh

# color var
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
MAGENTA="\033[35m"
CYAN="\033[36m"
RESET="\033[0m"

echo -e "${MAGENTA}Hello yuri!${RESET}"

CHECK_FILE=.yuri_check

if [ -f "$CHECK_FILE" ]; then
	echo -e "${GREEN}Found ${CHECK_FILE} in $(pwd)${RESET}"
else
	echo -e "${RED}Cannot find ${CHECK_FILE} in $(pwd), please generate sha256sum${RESET}"
	exit 1
fi

sha256sum -c "$CHECK_FILE"
