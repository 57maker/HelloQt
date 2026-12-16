---
trigger: always_on
---

# 編譯與測試 RAM 暫存規範（`/dev/shm`）

執行任何建置、編譯、測試或驗證指令時，**所有建置產物、編譯暫存檔、快取與測試輸出皆必須位於 `/dev/shm` 底下，禁止寫入專案目錄或本機磁碟**：

1. **建置目錄一律放 `/dev/shm`：**
   - 禁止在專案目錄或本機磁碟建立 `build/`、`out/` 或任何編譯輸出目錄。
   - 優先使用 `CMakePresets.json` 內建的 RAM preset（對應 `/dev/shm/MusicPlayer-build`）：
     - Configure：`TMPDIR=/dev/shm XDG_CACHE_HOME=/dev/shm/.cache cmake --preset pi5-debug`
     - Build：`TMPDIR=/dev/shm XDG_CACHE_HOME=/dev/shm/.cache cmake --build --preset pi5-debug`
   - 若需額外獨立建置或測試目標（例如單獨編譯小程式、切換 Release 等），必須明確指定 `-B /dev/shm/<name>-build` 或 `-o /dev/shm/<name>`。

2. **編譯器與工具的暫存檔及快取一律導向 `/dev/shm`：**
   - 執行 `cmake`、`ninja`、`make`、`ctest`、`gcc`/`g++`、`qmllint`、`qmlcachegen` 或執行檔驗證時，必須設定：
     - `TMPDIR=/dev/shm`（涵蓋 GCC/Clang/Linker/CMake/Qt 工具的中間暫存檔）
     - `XDG_CACHE_HOME=/dev/shm/.cache`（避免 Qt QML disk cache、fontconfig cache 寫入 `~/.cache`）
   - 若環境啟用 `ccache`，另設 `CCACHE_DIR=/dev/shm/.ccache`；無頭執行測試如需 `XDG_RUNTIME_DIR`，亦設為 `/dev/shm/runtime`。

3. **測試與驗證產生的臨時檔一律放 `/dev/shm`：**
   - 測試用暫存檔、log、驗證腳本輸出、截圖等皆須寫入 `/dev/shm/` 底下的專屬子目錄（例如 `/dev/shm/MusicPlayer-test/`），禁止寫入專案目錄或本機磁碟。
   - 驗證完成如需清理，僅刪除自行於 `/dev/shm/` 下建立的子目錄。
