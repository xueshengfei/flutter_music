@echo off
REM 进入当前脚本所在目录（确保在 RVC 根目录下执行）
cd /d %~dp0

REM 设置 Python 解释器路径
set PYTHON=.\runtime\python.exe

REM 打印 librosa 当前版本
echo 检查 librosa 版本...
%PYTHON% -c "import librosa; print('当前 librosa 版本:', librosa.__version__)"

REM 启动 FastAPI 服务（net_service.py）
echo 启动 net_service.py ...
%PYTHON% net_service.py

pause
