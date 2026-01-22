#!/bin/bash
# WhisperLiveKit セットアップスクリプト (CUDA 11 / Quadro P2200 sm_61対応)

set -e

VENV_DIR=".venv"

echo "=== WhisperLiveKit セットアップ (GPU対応) ==="
echo "対象GPU: Quadro P2200 (Compute Capability 6.1)"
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

# PyTorch 2.7.1 + CUDA 11.8
echo ""
echo "PyTorch 2.7.1 (CUDA 11.8) をインストール中..."
pip install torch==2.7.1+cu118 torchaudio==2.7.1+cu118 --extra-index-url https://download.pytorch.org/whl/cu118

# CUDA 11用ライブラリ
echo ""
echo "CUDA 11ライブラリをインストール中..."
pip install nvidia-cublas-cu11 nvidia-cudnn-cu11

# WhisperLiveKitと依存パッケージをインストール
echo ""
echo "WhisperLiveKitと依存パッケージをインストール中..."
pip install whisperlivekit fastapi "uvicorn[standard]" websockets

# ctranslate2をCUDA 11対応版にダウングレード
echo ""
echo "ctranslate2をCUDA 11対応版にダウングレード中..."
pip install ctranslate2==3.24.0 --force-reinstall

# NumPyをnumba互換バージョンにダウングレード
echo ""
echo "NumPyをダウングレード中..."
pip install "numpy<2.4"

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
