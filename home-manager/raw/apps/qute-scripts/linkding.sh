#!/usr/bin/env bash

LINKDING_URL="$1"
LINKDING_PATH="bookmarks/new"

if [ -z "$QUTE_URL" ]; then
    echo "message-error 'Failed to get url automatically.'" >> "$QUTE_FIFO"
fi

if [ -z "$QUTE_TITLE" ]; then
    echo "message-error 'Failed to get page title automatically.'" >> "$QUTE_FIFO"
fi

echo "open -t $LINKDING_URL/$LINKDING_PATH?url=$QUTE_URL&title=$QUTE_TITLE&auto_close" >> "$QUTE_FIFO"

echo "message-info 'Filled info to new bookmarks page!'" >> "$QUTE_FIFO"
