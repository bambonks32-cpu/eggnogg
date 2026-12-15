#!/bin/bash
# usage: fetch.sh URL outname
for i in 1 2 3 4 5 6; do c=$(curl -sL -A "Mozilla/5.0 (X11; Linux x86_64)" "$1" -o "dl/$2.html" -w "%{http_code}"); [ "$c" = 200 ] && break; sleep 15; done
echo "$1 -> $c"
python3 -I strip.py "dl/$2.html" > "dl/$2.txt"
