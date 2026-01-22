# WhisperLiveKit リアルタイム音声認識サーバー

WhisperLiveKitを使用したリアルタイム音声認識WebSocketサーバーのサンプルプロジェクトです。

## 動作環境

- Python 3.12
- FFmpeg
- ブラウザ（マイク対応）

## ファイル構成

```
transcription-test/
├── setup.sh          # セットアップスクリプト
├── run.sh            # 起動スクリプト
├── server.py         # FastAPI WebSocketサーバー
├── index.html        # ブラウザ用クライアント
├── requirements.txt  # 依存パッケージ
└── .venv/            # Python仮想環境 (setup.sh実行後に作成)
```

## セットアップ

### 1. FFmpegのインストール

```bash
sudo apt update && sudo apt install ffmpeg
```

### 2. Python仮想環境のセットアップ

```bash
./setup.sh
```

## 使い方

### サーバー起動

```bash
# CPUモード (デフォルト)
./run.sh

# モデル・言語を指定
WLK_MODEL=small WLK_LANG=ja ./run.sh

# GPUモード (Compute Capability 7.0以上のGPUが必要)
WLK_DEVICE=gpu ./run.sh
```

### ブラウザでアクセス

```
http://localhost:8000
```

「録音開始」ボタンを押すとリアルタイム文字起こしが開始されます。

## 環境変数

| 変数 | デフォルト | 説明 |
|------|------------|------|
| `WLK_MODEL` | base | Whisperモデル (tiny, base, small, medium, large-v3) |
| `WLK_LANG` | ja | 認識言語 (ja, en, auto など) |
| `WLK_DEVICE` | cpu | デバイス (cpu, gpu) |
| `WLK_HOST` | 0.0.0.0 | ホストアドレス |
| `WLK_PORT` | 8000 | ポート番号 |

## モデルの選択

| モデル | パラメータ | 精度 | 速度 |
|--------|-----------|------|------|
| tiny | 39M | 低 | 速い |
| base | 74M | 中 | 速い |
| small | 244M | 高 | やや遅い |
| medium | 769M | 高い | 遅い |
| large-v3 | 1550M | 最高 | 非常に遅い |

CPUモードの場合は`small`程度までが実用的です。

## GPU動作について

GPUモードを使用するには以下の条件が必要です:

- NVIDIA GPU (Compute Capability 7.0以上: V100, RTX 2000系以降)
- cuDNN 8がシステムにインストール済み

Quadro P2200 (Compute Capability 6.1) などPascal世代のGPUでは、現在のPyTorch/ctranslate2がサポートしていないためCPUモードのみ利用可能です。

## コマンドライン引数

`server.py`は以下の引数を直接指定することもできます:

```bash
source .venv/bin/activate
python server.py --model small --language ja --host 0.0.0.0 --port 8000 --diarization
```

| 引数 | 説明 |
|------|------|
| `--model` | Whisperモデル |
| `--language` | 認識言語 |
| `--host` | ホストアドレス |
| `--port` | ポート番号 |
| `--diarization` | 話者分離を有効にする |
