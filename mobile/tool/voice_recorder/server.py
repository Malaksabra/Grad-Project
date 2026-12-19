"""A small local page for recording the app's sentences in our own voices.

Run from the mobile folder:
    python tool/voice_recorder/server.py
then open http://localhost:8765 in Chrome or Edge.

phrases.json lists every sentence the app says, in the order the page
shows them; test/features/communication/spoken_phrases_test.dart keeps it in
step with the app. Each saved recording goes straight into
assets/audio/speech/ (boy) or assets/audio/speech_girl/ (girl) under the
sentence's file name, manifest.json is updated, and a copy is kept in the
backup folder named below. A sentence with no recording is read by the phone's voice. The page only works on
this computer (it listens on 127.0.0.1), because browsers allow the
microphone only on localhost or https.
"""

import base64
import hashlib
import json
import shutil
import sys
from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

PORT = 8765
HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
PHRASES = HERE / "phrases.json"

# The boy's clips are the ones the app plays today. The girl's clips are kept
# beside them until the app learns to pick a voice by the child's gender.
VOICES = {
    "boy": ROOT / "assets" / "audio" / "speech",
    "girl": ROOT / "assets" / "audio" / "speech_girl",
}

# Every save is also copied here, so no recording is lost if the project
# folder is changed or reset. takes/ keeps every attempt, newest included.
BACKUP = Path("D:/Grad-Project-Voice-Backup")
if not Path(BACKUP.anchor).exists():
    BACKUP = Path.home() / "Documents" / "Grad-Project-Voice-Backup"

# The teddy talks to the child, so these change when the child is a girl.
GIRL_FORMS = {
    "اتفرج كويس على اللي بيحصل.": "اتفرجي كويس على اللي بيحصل.",
    "اختار إزاي أقدر أساعدك.": "اختاري إزاي أقدر أساعدك.",
    "برافو! خلّصت كل المواقف.": "برافو! خلّصتي كل المواقف.",
    "دلوقتي ترد بإيه؟": "دلوقتي تردي بإيه؟",
    "دوس على الكارت اللي عايزه، وبعدين دوس قول.":
        "دوسي على الكارت اللي عايزاه، وبعدين دوسي قولي.",
    "شوف إيه اللي حصل بعد ردك.": "شوفي إيه اللي حصل بعد ردك.",
    "قولي فين بيوجعك.": "قوليلي فين بيوجعك.",
    "صاحبك افتكر إنك مش شايفه، وزعل شوية.":
        "صاحبك افتكر إنك مش شايفاه، وزعل شوية.",
}

PAIN_LEVELS = ["شوية", "متوسط", "كتير"]
ALLOWED_TYPES = {"mp3": "audio/mpeg", "wav": "audio/wav"}


def read_json(path: Path, empty):
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else empty


def write_json(path: Path, value) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2,
                               sort_keys=True) + "\n", encoding="utf-8")


def clip_stem(text: str) -> str:
    """A stable file name for a sentence, without extension."""
    return "s_" + hashlib.md5(text.encode("utf-8")).hexdigest()[:12]


def group_of(text: str) -> str:
    if "بتوجعني" in text or "بيوجعني" in text:
        return "الوجع"
    if text.startswith("أنا عايز"):
        return "أنا عايز"
    if text.endswith((".", "؟", "!")):
        return "كلام الدبدوب"
    return "طلب مساعدة"


GROUP_ORDER = ["كلام الدبدوب", "أنا عايز", "طلب مساعدة", "الوجع"]


def sort_key(text: str):
    group = group_of(text)
    if group == "الوجع":
        part, _, level = text.split(" ", 2)
        rank = PAIN_LEVELS.index(level) if level in PAIN_LEVELS else 9
        return (GROUP_ORDER.index(group), part, rank)
    return (GROUP_ORDER.index(group), text, 0)


def for_voice(text: str, voice: str) -> str:
    if voice != "girl":
        return text
    if text.startswith("أنا عايز "):
        return "أنا عايزة " + text[len("أنا عايز "):]
    return GIRL_FORMS.get(text, text)


def sentences(voice: str):
    return [for_voice(text, voice) for text in read_json(PHRASES, [])]


def phrase_list(voice: str):
    manifest = read_json(VOICES[voice] / "manifest.json", {})
    return [
        {"text": text, "group": group_of(text), "byPerson": text in manifest}
        for text in sentences(voice)
    ]


def back_up(voice: str, name: str) -> None:
    clips, folder = VOICES[voice], BACKUP / voice
    (folder / "takes").mkdir(parents=True, exist_ok=True)
    shutil.copy2(clips / name, folder / name)
    shutil.copy2(clips / "manifest.json", folder / "manifest.json")
    stamp = datetime.now().strftime("%Y%m%d-%H%M%S")
    stem, ext = name.rsplit(".", 1)
    shutil.copy2(clips / name, folder / "takes" / f"{stem}_{stamp}.{ext}")


class Handler(BaseHTTPRequestHandler):
    def send(self, status: int, body: bytes, kind: str) -> None:
        self.send_response(status)
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def send_json(self, value, status: int = 200) -> None:
        body = json.dumps(value, ensure_ascii=False).encode("utf-8")
        self.send(status, body, "application/json; charset=utf-8")

    def do_GET(self) -> None:
        url = urlparse(self.path)
        query = parse_qs(url.query)
        voice = query.get("voice", ["boy"])[0]
        if voice not in VOICES:
            self.send_json({"error": "unknown voice"}, 400)
            return
        if url.path == "/":
            page = (HERE / "index.html").read_bytes()
            self.send(200, page, "text/html; charset=utf-8")
        elif url.path == "/api/phrases":
            self.send_json(phrase_list(voice))
        elif url.path == "/api/clip":
            text = query.get("text", [""])[0]
            clips = VOICES[voice]
            name = read_json(clips / "manifest.json", {}).get(text)
            path = clips / name if name else None
            if not path or not path.exists():
                self.send_json({"error": "no clip"}, 404)
                return
            kind = ALLOWED_TYPES.get(path.suffix[1:], "application/octet-stream")
            self.send(200, path.read_bytes(), kind)
        else:
            self.send_json({"error": "not found"}, 404)

    def do_POST(self) -> None:
        if urlparse(self.path).path != "/api/clip":
            self.send_json({"error": "not found"}, 404)
            return
        length = int(self.headers.get("Content-Length", 0))
        body = json.loads(self.rfile.read(length))
        text, ext = body.get("text", ""), body.get("ext", "")
        voice = body.get("voice", "boy")
        if voice not in VOICES:
            self.send_json({"error": "unknown voice"}, 400)
            return
        clips = VOICES[voice]
        manifest_path = clips / "manifest.json"
        manifest = read_json(manifest_path, {})
        if text not in sentences(voice) or ext not in ALLOWED_TYPES:
            self.send_json({"error": "unknown sentence or format"}, 400)
            return

        audio = base64.b64decode(body.get("data", ""))
        if len(audio) < 1000:
            self.send_json({"error": "the recording is empty"}, 400)
            return

        clips.mkdir(parents=True, exist_ok=True)
        name = f"{clip_stem(text)}.{ext}"
        (clips / name).write_bytes(audio)
        old = manifest.get(text)
        if old and old != name and (clips / old).exists():
            (clips / old).unlink()
        manifest[text] = name
        write_json(manifest_path, manifest)
        try:
            back_up(voice, name)
            backed_up = True
        except OSError as error:
            print(f"Backup failed: {error}")
            backed_up = False
        print(f"Saved {voice} {name}  {text}")
        self.send_json({"file": name, "backedUp": backed_up})

    def log_message(self, *args) -> None:
        pass  # Keep the terminal quiet; saves are printed above.


if __name__ == "__main__":
    # The Windows terminal may not be UTF-8; Arabic must not crash a save.
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    print(f"Open http://localhost:{PORT} in Chrome or Edge.")
    print(f"Backups go to {BACKUP}")
    print("Keep this window open while recording. Close it to stop.")
    ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
