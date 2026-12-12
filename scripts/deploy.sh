#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
PROJECT_NAME="$(basename "${PROJECT_DIR}")"

APP_NAME="${PROJECT_NAME}"
NFS_SRC="~/Projects/${PROJECT_NAME}"
RAM_BUILD="/dev/shm/${PROJECT_NAME}-build"
TARGET_DIR="~/${PROJECT_NAME}"

echo "=== [1/3] 在 Pi 4 的純 RAM 執行 32-bit 增量編譯 ==="
ssh rpi4-build-server "
  if [ ! -f '${RAM_BUILD}/CMakeCache.txt' ]; then
    echo '>>> 偵測到尚未建立編譯快取，執行首次 CMake Configure...'
    cmake -S '${NFS_SRC}' -B '${RAM_BUILD}' -DCMAKE_BUILD_TYPE=Release -G Ninja
  fi
  cmake --build ${RAM_BUILD} --parallel
"

echo "=== [2/3] 部署執行檔至 Pi Zero 2 W ==="
ssh rpi4-build-server "
  ssh rpi-zero2w.local 'mkdir -p ${TARGET_DIR} && pkill -x ${APP_NAME} || true' &&
  rsync -az ${RAM_BUILD}/${APP_NAME} rpi-zero2w.local:${TARGET_DIR}/
"

echo "=== [3/3] 在 Pi Zero 2 W 啟動 EGLFS 畫面 ==="
ssh -t rpi-zero2w.local "
  export QT_QPA_PLATFORM=eglfs
  export QT_QPA_EGLFS_INTEGRATION=eglfs_kms
  export QT_QPA_EGLFS_ALWAYS_SET_MODE=1
  export QT_QPA_EGLFS_HIDECURSOR=1
  ${TARGET_DIR}/${APP_NAME}
"