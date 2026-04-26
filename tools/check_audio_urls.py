import urllib.request

urls = [
    'https://interactive-examples.mdn.mozilla.net/media/examples/t-rex-roar.ogg',
    'https://actions.google.com/sounds/v1/ambiences/forest_stream.ogg',
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
]

for url in urls:
    try:
        req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=15) as r:
            print(url)
            print(' status:', r.status)
            print(' content-type:', r.headers.get('Content-Type'))
            print(' length:', r.headers.get('Content-Length'))
            print(' first-bytes:', r.read(16))
    except Exception as e:
        print(url)
        print(' ERROR:', type(e).__name__, e)
    print('---')
