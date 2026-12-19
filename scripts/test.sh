#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build/tests
xcrun clang -std=c11 -Wall -Wextra -Werror -fsanitize=undefined Tests/AudioBufferSafetyTests.c -o .build/tests/audio-buffer-safety
.build/tests/audio-buffer-safety
xcrun clang -std=gnu11 -fobjc-arc -mmacosx-version-min=14.2 -Wall -Wextra -Werror -fsanitize=undefined \
    Tests/PanelPresentationTests.m -framework AppKit -framework CoreGraphics -o .build/tests/panel-presentation
.build/tests/panel-presentation
