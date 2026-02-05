#!/bin/bash

# color var
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
BLUE="\033[34m"
MAGENTA="\033[35m"
CYAN="\033[36m"
RESET="\033[0m"

echo -e "${MAGENTA}Hello Yuri!!!${RESET}"

# create temp files
TMP_FILES=$(mktemp)
TMP_CLEAN=$(mktemp)
TMP_NEW_FILES=$(mktemp)

# delete temp files automatically
trap 'rm -f "$TMP_FILES" "$TMP_CLEAN" "$TMP_NEW_FILES"' EXIT

# set check file name
CHECK_FILE=".yuri_check"

# initialize check file
if [ -f "$CHECK_FILE" ]; then
	echo -e "${GREEN}File $CHECK_FILE exists, continue.${RESET}"
else
	echo -e "${YELLOW}File $CHECK_FILE not exists, create new one.${RESET}"
	if touch "$CHECK_FILE"; then
		echo -e "${GREEN}create successfully${RESET}"
	else
		echo -e "${RED}Failed to create file $CHECK_FILE, please check your disk usage or accessbility${RESET}"
		exit 1
	fi
fi

# delete invalid checksums
find . -type f ! -name "$(basename "$CHECK_FILE")" -print0 > "$TMP_FILES"

echo -e "${YELLOW}Cleaning invalid checksum entries...${RESET}"

while IFS= read -r line; do
    file=$(printf "%s\n" "$line" | awk '{print $NF}')

    # if checksums is in files (NUL-safe)
    if grep -zFqx "$file" "$TMP_FILES"; then
        printf "%s\n" "$line" >> "$TMP_CLEAN"
    else
        echo -e "${RED}Removed invalid entry: $file${RESET}"
    fi
done < "$CHECK_FILE"

mv "$TMP_CLEAN" "$CHECK_FILE"


# get new files
find . -type f ! -name "$(basename "$CHECK_FILE")" -print0 | grep -zvFf <(awk 'NF {print $NF}' $CHECK_FILE) > "$TMP_NEW_FILES"

if [ ! -s "$TMP_NEW_FILES" ]; then
	echo -e "${GREEN}No additional checksums need to be generated.${RESET}"
	exit 0
fi

echo -e "${GREEN}Find new files: ${RESET}"
while IFS= read -r -d '' file; do
	echo -e "${CYAN}$file${RESET}"
done < "$TMP_NEW_FILES"

read -p "Do you want to continue(y/n): " choice

case "$choice" in
	y|Y )
		;;
	n|N )
		echo -e "${RED}User cancelled${RESET}"
		exit 0
		;;
	* )
		echo -e "${RED}Invalid input${RESET}"
		exit 1
		;;
esac

echo "Generating SHA256 hash..."


# count total files:
TOTAL=$(tr -cd '\0' < "$TMP_NEW_FILES" | wc -c)
COUNT=0

# process each file
while IFS= read -r -d '' file; do
	COUNT=$((COUNT+1))
        echo -e "${YELLOW}[$COUNT/$TOTAL]${RESET} ${GREEN}$file${RESET}"
	sha256sum "$file" | tee -a "$CHECK_FILE"
done < "$TMP_NEW_FILES"

echo -e "${GREEN}Successfully generate checksums${RESET}"
