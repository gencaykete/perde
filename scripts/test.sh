#!/bin/sh
# Swift Testing ships with the Command Line Tools, but SwiftPM does not look for it there without full Xcode.
cd "$(dirname "$0")/.."
f=/Library/Developer/CommandLineTools/Library/Developer/Frameworks
if [ "$(xcode-select -p)" = /Library/Developer/CommandLineTools ]; then
  exec swift test -Xswiftc -F -Xswiftc $f -Xlinker -F -Xlinker $f -Xlinker -rpath -Xlinker $f -Xlinker -rpath -Xlinker ${f%/Frameworks}/usr/lib "$@"
fi
exec swift test "$@"
