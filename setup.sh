#!/bin/bash
# WhisperLiveKit セットアップスクリプト (CUDA 12 / RTX 4060対応)

set -e

VENV_DIR=".venv"

echo "=== WhisperLiveKit セットアップ (GPU対応) ==="
echo "対象GPU: RTX 4060 (Compute Capability 8.9)"
echo ""

# 既存の仮想環境を削除するか確認
if [ -d "$VENV_DIR" ]; then
    echo "既存の仮想環境を削除しますか? (y/N)"
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        rm -rf "$VENV_DIR"
        echo "仮想環境を削除しました"
    fi
fi

# 仮想環境の作成
if [ ! -d "$VENV_DIR" ]; then
    echo "仮想環境を作成中..."
    python3 -m venv "$VENV_DIR"
    echo "仮想環境を作成しました: $VENV_DIR"
fi

# 仮想環境を有効化
echo ""
echo "仮想環境を有効化中..."
source "$VENV_DIR/bin/activate"

# pipをアップグレード
echo ""
echo "pipをアップグレード中..."
pip install --upgrade pip

# PyTorch 2.6.0 + CUDA 12.4
echo ""
echo "PyTorch 2.6.0 (CUDA 12.4) をインストール中..."
pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124

# CUDA 12用ライブラリ (cuBLASはCTranslate2が使用)
echo ""
echo "CUDA 12ライブラリをインストール中..."
pip install nvidia-cublas-cu12

# WhisperLiveKitと依存パッケージをインストール
echo ""
echo "WhisperLiveKitと依存パッケージをインストール中..."
pip install whisperlivekit fastapi "uvicorn[standard]" websockets

# NumPyをnumba互換バージョンに調整（必要に応じて）
echo ""
echo "NumPyのバージョンを調整中..."
pip install "numpy<2.0"

echo ""
echo "=== セットアップ完了 ==="
echo ""
echo "使い方:"
echo "  1. 仮想環境を有効化:"
echo "     source $VENV_DIR/bin/activate"
echo ""
echo "  2. サーバーを起動:"
echo "     ./run.sh"
echo ""
echo "  3. ブラウザでアクセス:"
echo "     http://localhost:8000"
