#!/bin/bash
# Double-click to open the blog editor (Keystatic).
# Starts the local Astro dev server and opens /keystatic in your browser.
# To stop: close this Terminal window, or press Ctrl+C.
cd "$(dirname "$0")" || exit 1
echo "Opening the blog editor…  (close this window or press Ctrl+C to stop)"
exec npm run edit
