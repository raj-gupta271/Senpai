#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export MACOSX_DEPLOYMENT_TARGET=15.0
mkdir -p .build/tests
swiftc Sources/Cron.swift Tests/main.swift -o .build/tests/schedules
.build/tests/schedules
swiftc Sources/Reminder.swift Sources/Cron.swift Tests/Migration.swift -o .build/tests/migration
.build/tests/migration
swiftc -swift-version 5 -D TESTING Sources/*.swift Tests/CalendarTests.swift -o .build/tests/calendar
.build/tests/calendar
if [[ "${1:-}" == "--interactive" ]]; then
    swiftc -swift-version 5 -D TESTING Sources/*.swift Tests/Check.swift -o .build/tests/preview
    (cd .build/tests && ./preview)
fi
