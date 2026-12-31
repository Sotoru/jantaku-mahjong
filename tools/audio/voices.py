"""Generates the call voices with a local VOICEVOX engine.

docker run --rm -p 50021:50021 voicevox/voicevox_engine:cpu-latest
python3 tools/audio/voices.py
"""
import json, pathlib, urllib.parse, urllib.request

ENGINE = 'http://localhost:50021'
OUT = pathlib.Path(__file__).resolve().parents[2] / 'app/assets/audio/voice'
# One voice per seat. Terms: credit "VOICEVOX:<name>" in the app and NOTICE.
VOICES = {0: 11, 1: 13, 2: 12, 3: 2}  # 玄野武宏, 青山龍星, 白上虎太郎, 四国めたん
LINES = {'riichi': 'リーチ', 'pon': 'ポン', 'chi': 'チー', 'kan': 'カン',
         'ron': 'ロン', 'tsumo': 'ツモ'}


def post(path, body=None, **q):
    url = f'{ENGINE}{path}?{urllib.parse.urlencode(q)}'
    data = json.dumps(body).encode() if body is not None else b''
    req = urllib.request.Request(url, data, {'Content-Type': 'application/json'})
    return urllib.request.urlopen(req).read()


for seat, speaker in VOICES.items():
    for key, text in LINES.items():
        query = json.loads(post('/audio_query', text=text, speaker=speaker))
        query.update(speedScale=1.1, volumeScale=1.2, outputSamplingRate=24000,
                     prePhonemeLength=0.0, postPhonemeLength=0.05)
        (OUT / str(seat)).mkdir(parents=True, exist_ok=True)
        (OUT / str(seat) / f'{key}.wav').write_bytes(
            post('/synthesis', query, speaker=speaker))
print('ok')
