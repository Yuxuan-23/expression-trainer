#!/bin/bash
# 表达训练系统启动脚本（便携版）
# 用法: ./start.sh
# 依赖: Node.js 18+（系统 PATH 中可找到即可）

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

# 检查 Node.js
if ! command -v node &>/dev/null; then
    echo "❌ 未找到 Node.js，请先安装 Node.js 18+"
    echo "   macOS:  brew install node"
    echo "   或从 https://nodejs.org 下载"
    exit 1
fi

NODE_BIN="$(command -v node)"

# 检查依赖是否已安装
if [ ! -d "node_modules" ]; then
    echo "📦 首次运行，正在安装依赖..."
    echo "   （国内用户推荐使用镜像加速: ELECTRON_MIRROR=https://npmmirror.com/mirrors/electron/ npm install --registry=https://registry.npmmirror.com）"
    npm install
    echo ""
fi

# 检查模型文件
MODEL_DIR="models/sherpa-onnx-streaming-paraformer-bilingual-zh-en"
if [ ! -f "$MODEL_DIR/encoder.int8.onnx" ] || [ ! -f "$MODEL_DIR/decoder.int8.onnx" ] || [ ! -f "$MODEL_DIR/tokens.txt" ]; then
    echo "⚠️  语音识别模型未找到，正在从镜像下载..."
    mkdir -p "$MODEL_DIR"
    BASE_URL="https://hf-mirror.com/csukuangfj/sherpa-onnx-streaming-paraformer-bilingual-zh-en/resolve/main"
    curl -L -o "$MODEL_DIR/tokens.txt" "$BASE_URL/tokens.txt"
    curl -L -o "$MODEL_DIR/encoder.int8.onnx" "$BASE_URL/encoder.int8.onnx"
    curl -L -o "$MODEL_DIR/decoder.int8.onnx" "$BASE_URL/decoder.int8.onnx"
    echo "   模型下载完成"
    echo ""
fi

echo "🚀 启动表达训练系统..."
echo "   Node: $NODE_BIN ($($NODE_BIN --version))"
echo "   目录: $SCRIPT_DIR"
echo ""

# 优先启动打包版 .app（macOS），否则用开发模式
if [ -d "dist/宇宙无敌表达训练.app" ]; then
    open "dist/宇宙无敌表达训练.app"
else
    npx electron .
fi
