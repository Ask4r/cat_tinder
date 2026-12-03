"""Version planning and read-only release safeguards. No third-party Python packages."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
from dataclasses import dataclass


@dataclass(frozen=True, order=True)
class Version:
    major: int
    minor: int
    patch: int
    build: int

    @classmethod
    def parse(cls, text):
        number = r'(0|[1-9][0-9]*)'
        match = re.fullmatch(rf'{number}\.{number}\.{number}\+([1-9][0-9]*)', text)
        if not match:
            raise ValueError('Expected version MAJOR.MINOR.PATCH+BUILD')
        value = cls(*(int(part) for part in match.groups()))
        if value.build > 2100000000:
            raise ValueError('Android versionCode exceeds its supported maximum')
        return value

    @property
    def name(self):
        return f'{self.major}.{self.minor}.{self.patch}'

    @property
    def tag(self):
        return f'v{self.name}'

    def __str__(self):
        return f'{self.name}+{self.build}'

    def bump(self, kind):
        values = {'patch': (self.major, self.minor, self.patch + 1),
                  'minor': (self.major, self.minor + 1, 0),
                  'major': (self.major + 1, 0, 0)}
        parts = values[kind]
        return Version.parse('.'.join(map(str, parts)) + f'+{self.build + 1}')


def read_version(text):
    matches = re.findall(r'^version:\s*(\S+)\s*$', text, re.MULTILINE)
    if len(matches) != 1:
        raise ValueError('pubspec.yaml must have one unquoted version field')
    return Version.parse(matches[0])


def plan_release(current, previous, sha):
    for version, commit in previous:
        if current.name == version.name:
            if current != version:
                raise ValueError('An existing release version cannot use a new build number')
            # Still reject a rollback to an older released version.
            if any(v > current for v, _ in previous):
                raise ValueError('Release version downgrade')
            return 'resume' if sha == commit else 'skip'
    if previous:
        if current <= max(v for v, _ in previous):
            raise ValueError('Release version must increase')
        if current.build <= max(v.build for v, _ in previous):
            raise ValueError('Android build number must increase')
    return 'build'


def run(*args, **kwargs):
    return subprocess.check_output(args, text=True, **kwargs).strip()


def api(path):
    return json.loads(run('gh', 'api', path))


def releases(repo):
    pages = run('gh', 'api', '--paginate', '--slurp', f'repos/{repo}/releases?per_page=100')
    return [release for page in json.loads(pages) for release in page]


def output(**values):
    with open(os.environ['GITHUB_OUTPUT'], 'a') as file:
        for key, value in values.items():
            file.write(f'{key}={value}\n')


def known_versions():
    previous = []
    for tag in run('git', 'tag', '--list', 'v*').splitlines():
        if not re.fullmatch(r'v[0-9]+\.[0-9]+\.[0-9]+', tag):
            continue
        version = read_version(run('git', 'show', f'{tag}:pubspec.yaml'))
        if version.tag != tag:
            raise ValueError(f'{tag} disagrees with its pubspec version')
        previous.append((version, run('git', 'rev-parse', f'{tag}^{{commit}}')))
    return previous


def prepare():
    version = read_version(Path('pubspec.yaml').read_text())
    sha = run('git', 'rev-parse', 'HEAD')
    mode = plan_release(version, known_versions(), sha)
    existing = next((r for r in releases(os.environ['GITHUB_REPOSITORY'])
                     if r['tag_name'] == version.tag), None)
    if existing and not existing['draft']:
        mode = 'skip'
    output(build=str(mode != 'skip').lower(), version=version.name,
           build_number=version.build, tag=version.tag, sha=sha)
    with open(os.environ['GITHUB_STEP_SUMMARY'], 'a') as file:
        file.write(f'### Release plan\n`{version}` at `{sha}`: **{mode}**.\n')


def preflight(directory):
    repo = os.environ['GITHUB_REPOSITORY']
    sha = os.environ['RELEASE_SHA']
    version = read_version(Path('pubspec.yaml').read_text())
    if sha != run('git', 'rev-parse', 'HEAD'):
        raise ValueError('Release checkout SHA mismatch')
    artifact = Path(directory)
    apk = artifact / f'cat-tinder-{version.name}.apk'
    checksum = artifact / 'SHA256SUMS'
    expected = hashlib.sha256(apk.read_bytes()).hexdigest()
    if checksum.read_text() != f'{expected}  {apk.name}\n':
        raise ValueError('APK checksum mismatch')
    metadata = json.loads((artifact / 'build.json').read_text())
    if metadata != {'sha': sha, 'version': str(version)}:
        raise ValueError('Artifact source/version mismatch')
    previous = known_versions()
    existing_tags = dict((v.tag, commit) for v, commit in previous)
    if version.tag in existing_tags:
        if existing_tags[version.tag] != sha:
            raise ValueError('Refusing to move an existing release tag')
    plan_release(version, previous, sha)
    release = next((r for r in releases(repo) if r['tag_name'] == version.tag), None)
    if release and not release['draft']:
        raise ValueError('Refusing to change a published release')
    # An interrupted upload may be resumed, but existing assets are never clobbered.
    assets = api(f'repos/{repo}/releases/{release["id"]}/assets?per_page=100') if release else []
    for path in [apk, checksum, artifact / 'build.json']:
        asset = next((a for a in assets if a['name'] == path.name), None)
        if asset:
            result = subprocess.check_output(['gh', 'api',
                f'repos/{repo}/releases/assets/{asset["id"]}',
                '-H', 'Accept: application/octet-stream'])
            if hashlib.sha256(result).digest() != hashlib.sha256(path.read_bytes()).digest():
                raise ValueError(f'Existing draft asset differs: {path.name}; refusing replacement')
    output(existing=str(release is not None).lower(),
           tag_exists=str(version.tag in existing_tags).lower(), tag=version.tag,
           version=version.name)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('command', choices=['plan', 'preflight'])
    parser.add_argument('--directory', default='dist')
    args = parser.parse_args()
    if args.command == 'plan':
        prepare()
    else:
        preflight(args.directory)
