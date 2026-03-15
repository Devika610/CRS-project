import whisper
import sys
import librosa
import noisereduce as nr
import soundfile as sf

model = whisper.load_model("tiny")

audio_path = sys.argv[1]
lang = sys.argv[2] if len(sys.argv) > 2 else "en"

# 🔊 Load audio
audio, sr = librosa.load(audio_path, sr=None)

# 🔇 Reduce noise
reduced_noise = nr.reduce_noise(y=audio, sr=sr)

# Save cleaned audio temporarily
clean_path = "clean_audio.wav"
sf.write(clean_path, reduced_noise, sr)

# 🎤 Transcribe cleaned audio
result = model.transcribe(clean_path, language=lang, fp16=False)

print(result["text"])