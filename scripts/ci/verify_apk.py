"""Verify package metadata and signing identity before uploading the release."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess


def main():
    apk = Path('build/app/outputs/flutter-apk/app-release.apk')
    sdk = Path(os.environ['ANDROID_HOME'])
    candidates = [p for p in (sdk / 'build-tools').iterdir() if re.fullmatch(r'\d+\.\d+\.\d+', p.name)]
    tools = max(candidates, key=lambda p: tuple(map(int, p.name.split('.'))))
    cert = os.environ.get('ANDROID_CERT_SHA256', '').replace(':', '').lower()
    if not re.fullmatch(r'[0-9a-f]{64}', cert):
        raise ValueError('Set ANDROID_CERT_SHA256 to the release certificate SHA-256 fingerprint')
    signed = subprocess.check_output([str(tools / 'apksigner'), 'verify', '--print-certs', str(apk)], text=True)
    fingerprints = re.findall(r'Signer #\d+ certificate SHA-256 digest: ([0-9a-fA-F]+)', signed)
    if [f.lower() for f in fingerprints] != [cert]:
        raise ValueError('APK certificate does not match ANDROID_CERT_SHA256')
    badging = subprocess.check_output([str(tools / 'aapt'), 'dump', 'badging', str(apk)], text=True)
    package = re.search(r"package: name='([^']+)' versionCode='([^']+)' versionName='([^']+)'", badging)
    version, build = os.environ['RELEASE_VERSION'], os.environ['RELEASE_BUILD']
    if not package or package.groups() != ('com.example.cat_tinder', build, version):
        raise ValueError('APK application ID or version differs from release plan')
    dist = Path('dist')
    dist.mkdir(exist_ok=True)
    target = dist / f'cat-tinder-{version}.apk'
    shutil.copyfile(apk, target)
    digest = hashlib.sha256(target.read_bytes()).hexdigest()
    (dist / 'SHA256SUMS').write_text(f'{digest}  {target.name}\n')
    (dist / 'build.json').write_text(json.dumps({'sha': os.environ['RELEASE_SHA'], 'version': f'{version}+{build}'}) + '\n')


if __name__ == '__main__':
    main()
