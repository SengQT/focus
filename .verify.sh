set -euo pipefail
test -x install.sh
bash -n install.sh
luac -p app/hypr.lua
/usr/lib/qt6/bin/qmllint app/timer.mjs
/usr/lib/qt6/bin/qmllint --max-warnings 0 --import disable --uncreatable-type disable app/*.qml
test/test-timer.mjs
test/test-app
