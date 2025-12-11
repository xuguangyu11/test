#!/bin/bash

# Beta Zip Package Upload Tool
# Usage: ./upload-beta.sh "zip-file-path" "target-server-url"
# Example: ./upload-beta.sh "./app.zip" "http://172.20.8.20/"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
GRAY='\033[0;37m'
NC='\033[0m' # No Color

# Check arguments
if [ -z "$1" ]; then
    echo ""
    echo "========================================"
    echo "   Beta Zip Package Upload Tool"
    echo "========================================"
    echo ""
    echo "Usage: $0 \"zip-file-path\" \"target-server-url\""
    echo "Example: $0 \"./app.zip\" \"http://172.20.8.20/\""
    echo ""
    exit 1
fi

if [ -z "$2" ]; then
    echo -e "${RED}Error: Target server URL is required${NC}"
    echo "Usage: $0 \"zip-file-path\" \"target-server-url\""
    exit 1
fi

ZIP_PATH="$1"
TARGET="$2"

# Check if file exists
if [ ! -f "$ZIP_PATH" ]; then
    echo -e "${RED}Error: File not found: $ZIP_PATH${NC}"
    exit 1
fi

# Check if file is zip
if [[ ! "$ZIP_PATH" =~ \.zip$ ]]; then
    echo -e "${RED}Error: File must be .zip format${NC}"
    exit 1
fi

# Get file size
FILE_SIZE=$(stat -f%z "$ZIP_PATH" 2>/dev/null || stat -c%s "$ZIP_PATH" 2>/dev/null)
echo -e "${GRAY}File size: $FILE_SIZE bytes${NC}"

# Ensure target URL ends with /
TARGET=$(echo "$TARGET" | sed 's/[[:space:]]*$//')
if [[ ! "$TARGET" =~ /$ ]]; then
    TARGET="$TARGET/"
fi

UPLOAD_URL="${TARGET}kindlink/frontend/updateBetaVersion"

echo ""
echo -e "${YELLOW}Uploading...${NC}"
echo "File: $ZIP_PATH"
echo "Target: $UPLOAD_URL"
echo ""

# Check if curl is available
if ! command -v curl &> /dev/null; then
    echo -e "${RED}Error: curl is not installed${NC}"
    echo "Please install curl: brew install curl (on Mac) or apt-get install curl (on Linux)"
    exit 1
fi

# Upload using curl
RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
    -F "file=@$ZIP_PATH" \
    "$UPLOAD_URL")

# Extract HTTP status code (last line)
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
# Extract response body (all lines except last)
RESPONSE_BODY=$(echo "$RESPONSE" | sed '$d')

echo ""
if [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 300 ]; then
    echo -e "${GREEN}Upload successful!${NC}"
    echo -e "${GRAY}Response: $RESPONSE_BODY${NC}"
    exit 0
else
    echo -e "${RED}Upload failed!${NC}"
    echo -e "${RED}Status: $HTTP_CODE${NC}"
    echo -e "${RED}Response: $RESPONSE_BODY${NC}"
    exit 1
fi
