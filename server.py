"""
WhisperLiveKit WebSocket Server Sample
リアルタイム音声認識サーバー
"""

import asyncio
from contextlib import asynccontextmanager
from dataclasses import asdict, is_dataclass
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.responses import HTMLResponse
from whisperlivekit import AudioProcessor, TranscriptionEngine
import uvicorn
import argparse


def to_dict(obj):
    """オブジェクトを辞書に変換"""
    if is_dataclass(obj):
        return asdict(obj)
    elif hasattr(obj, '__dict__'):
        return obj.__dict__
    else:
        return obj

# グローバル変数
transcription_engine = None


@asynccontextmanager
async def lifespan(app: FastAPI):
    """アプリケーションのライフサイクル管理"""
    global transcription_engine

    # サーバー起動時にTranscriptionEngineを初期化
    print("TranscriptionEngineを初期化中...")
    transcription_engine = TranscriptionEngine(
        model_size=app.state.model_name,
        diarization=app.state.diarization,
        lan=app.state.language
    )
    print("TranscriptionEngine初期化完了")

    yield

    # シャットダウン時のクリーンアップ
    print("サーバーをシャットダウン中...")


app = FastAPI(lifespan=lifespan)


async def handle_websocket_results(websocket: WebSocket, results_generator):
    """
    音声認識結果をWebSocket経由でクライアントに送信

    Args:
        websocket: WebSocket接続
        results_generator: 認識結果のジェネレータ
    """
    try:
        async for response in results_generator:
            # FrontDataオブジェクトを辞書に変換
            data = to_dict(response)
            await websocket.send_json(data)
        await websocket.send_json({"type": "ready_to_stop"})
    except WebSocketDisconnect:
        print("クライアントが切断しました")


@app.websocket("/asr")
async def websocket_endpoint(websocket: WebSocket):
    """
    WebSocketエンドポイント - 音声ストリームを受信して文字起こしを返す
    """
    global transcription_engine

    await websocket.accept()
    print("新しいWebSocket接続を確立")

    # AudioProcessorを作成
    audio_processor = AudioProcessor(
        transcription_engine=transcription_engine
    )

    # 結果ジェネレータを作成
    results_generator = await audio_processor.create_tasks()

    # 結果送信タスクを開始
    results_task = asyncio.create_task(
        handle_websocket_results(websocket, results_generator)
    )

    try:
        while True:
            # 音声データを受信
            message = await websocket.receive_bytes()
            # 音声データを処理
            await audio_processor.process_audio(message)
    except WebSocketDisconnect:
        print("WebSocket接続が切断されました")
    except Exception as e:
        print(f"エラーが発生しました: {e}")
    finally:
        # クリーンアップ
        results_task.cancel()
        try:
            await results_task
        except asyncio.CancelledError:
            pass


@app.get("/")
async def get_index():
    """テスト用HTMLページを返す"""
    with open("index.html", "r", encoding="utf-8") as f:
        return HTMLResponse(content=f.read())


@app.get("/health")
async def health_check():
    """ヘルスチェックエンドポイント"""
    return {"status": "ok"}


def main():
    parser = argparse.ArgumentParser(description="WhisperLiveKit WebSocket Server")
    parser.add_argument("--host", type=str, default="0.0.0.0", help="ホストアドレス")
    parser.add_argument("--port", type=int, default=8000, help="ポート番号")
    parser.add_argument("--model", type=str, default="base",
                        help="Whisperモデル (tiny, base, small, medium, large-v3)")
    parser.add_argument("--language", type=str, default="ja",
                        help="認識言語 (ja, en, auto など)")
    parser.add_argument("--diarization", action="store_true",
                        help="話者分離を有効にする")

    args = parser.parse_args()

    # アプリケーションの状態を設定
    app.state.model_name = args.model
    app.state.language = args.language
    app.state.diarization = args.diarization

    print(f"サーバー設定:")
    print(f"  - ホスト: {args.host}")
    print(f"  - ポート: {args.port}")
    print(f"  - モデル: {args.model}")
    print(f"  - 言語: {args.language}")
    print(f"  - 話者分離: {args.diarization}")

    uvicorn.run(app, host=args.host, port=args.port)


if __name__ == "__main__":
    main()
