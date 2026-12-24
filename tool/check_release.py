#!/usr/bin/env python3
"""Refuses an Android file that is not the real AskVi app.

    python3 tool/check_release.py app-release.apk [more files]

It looks inside the compiled app for every phone type: the live server address must be
there, and the sample company, test servers and demo sign-in must not.
"""
import re
import sys
import zipfile

LIVE = b'https://api.askvi.ae'
SAMPLE = [b'Al Noor Trading', b'Gulf Star Trading', b'demo-1']
TEST_SERVERS = re.compile(rb'https?://(?:localhost|127\.0\.0\.1|10\.0\.2\.2|[a-z0-9-]*test[a-z0-9-]*\.askvi\.ae|[a-z0-9-]*staging[a-z0-9-]*\.askvi\.ae)')


def problems(path):
    found = []
    with zipfile.ZipFile(path) as z:
        libs = [n for n in z.namelist() if n.endswith('/libapp.so')]
        if not libs:
            return ['no compiled app inside (is this a debug build?)']
        for name in libs:
            data = z.read(name)
            if LIVE not in data:
                found.append(f'{name}: the live server address is missing')
            found += [f'{name}: sample data "{s.decode()}" is inside' for s in SAMPLE if s in data]
            found += [f'{name}: test server {m.decode()}' for m in sorted(set(TEST_SERVERS.findall(data)))]
    return found


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    bad = False
    for path in sys.argv[1:]:
        issues = problems(path)
        bad = bad or bool(issues)
        print(('DO NOT RELEASE  ' if issues else 'OK  ') + path)
        for issue in issues:
            print('   ' + issue)
    sys.exit(1 if bad else 0)
