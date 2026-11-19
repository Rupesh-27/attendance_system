import time
import sys
from huggingface_hub import snapshot_download
from faster_whisper import WhisperModel

print("=========================================================")
print(" Fetching remaining Faster-Whisper 'small' files...")
print(" (Note: The main 483 MB model is already on your laptop)")
print("=========================================================\n")

max_retries = 5
success = False

for attempt in range(1, max_retries + 1):
    try:
        print(f"[Attempt {attempt}/{max_retries}] Connecting to Hugging Face...")
        path = snapshot_download(
            repo_id="Systran/faster-whisper-small",
            max_workers=1,
            resume_download=True
        )
        print(f"\n[OK] Model snapshot verified at: {path}")
        print("[OK] Initializing Faster-Whisper 'small' (CPU, int8)...")
        model = WhisperModel("small", device="cpu", compute_type="int8")
        print("\n=========================================================")
        print(" SUCCESS! Faster-Whisper 'small' is 100% ready!")
        print(" You can now run .\\run_server.bat without any downloads.")
        print("=========================================================")
        success = True
        break
    except Exception as e:
        print(f"\n[WARN] Attempt {attempt} failed: {e}")
        if attempt < max_retries:
            print("Retrying in 2 seconds...\n")
            time.sleep(2)
        else:
            print("\n[ERROR] Failed after multiple retries. Please check your internet connection.")
            sys.exit(1)
