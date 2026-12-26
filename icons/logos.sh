#!/bin/bash
# The plates round the icons of installed programs are made by plates.py now, and build.py runs it; this stays for those who call it by habit.
exec python3 "$(dirname "$0")/plates.py" "$@"
