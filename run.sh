#!/bin/bash
# WhisperLiveKit 起動スクリプト

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VENV_DIR="$SCRIPT_DIR/.venv"

# 仮想環境の存在確認
if [ ! -d "$VENV_DIR" ]; then
    echo "エラー: 仮想環境が見つかりません"
    echo "先に ./setup.sh を実行してください"
    exit 1
fi

# 仮想環境を有効化
source "$VENV_DIR/bin/activate"

# デフォルト設定
WLK_MODEL="${WLK_MODEL:-base}"
WLK_LANG="${WLK_LANG:-ja}"
WLK_HOST="${WLK_HOST:-0.0.0.0}"
WLK_PORT="${WLK_PORT:-8000}"
WLK_DEVICE="${WLK_DEVICE:-cpu}"  # cpu または gpu

# デバイス設定
if [ "$WLK_DEVICE" = "gpu" ]; then
    # GPU モード: CUDA 11ライブラリパスを設定
    SITE_PACKAGES="$VENV_DIR/lib/python3.12/site-packages"
    export LD_LIBRARY_PATH="$SITE_PACKAGES/ctranslate2.libs:$SITE_PACKAGES/nvidia/cublas/lib:$SITE_PACKAGES/nvidia/cudnn/lib:$LD_LIBRARY_PATH"
    DEVICE_MODE="GPU"
else
    # CPU モード: CUDAを無効化
    export CUDA_VISIBLE_DEVICES=""
    DEVICE_MODE="CPU"
fi

echo "=== WhisperLiveKit サーバー起動 ==="
echo "モデル: $WLK_MODEL"
echo "言語: $WLK_LANG"
echo "デバイス: $DEVICE_MODE"
echo "アドレス: http://$WLK_HOST:$WLK_PORT"
echo ""

# サーバー起動
python "$SCRIPT_DIR/server.py" \
    --model "$WLK_MODEL" \
    --language "$WLK_LANG" \
    --host "$WLK_HOST" \
    --port "$WLK_PORT" \
    "$@"
