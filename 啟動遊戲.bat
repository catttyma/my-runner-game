@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo 正在啟動本機伺服器，瀏覽器會自動開啟遊戲...
echo 遊玩期間請不要關閉這個視窗。
where py >nul 2>nul && (start "" http://localhost:8000/index.html & py -m http.server 8000 & goto :eof)
where python >nul 2>nul && (start "" http://localhost:8000/index.html & python -m http.server 8000 & goto :eof)
where npx >nul 2>nul && (start "" http://localhost:8000/index.html & npx --yes http-server -p 8000 -c-1 & goto :eof)
echo 找不到 Python 或 Node.js，請先安裝其中一個，或在 VS Code 安裝 Live Server 擴充功能後，對 index.html 按右鍵選 Open with Live Server。
pause
