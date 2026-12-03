"""Prepare validated changes for create-pull-request from trusted main tooling."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
from urllib.parse import quote
from release import api, output, read_version, run


def resolve(branch, expected):
    subprocess.run(['git', 'check-ref-format', '--branch', branch], check=True, stdout=subprocess.DEVNULL)
    if not re.fullmatch(r'[0-9a-f]{40}', expected):
        raise ValueError('Supply the full 40-character source head SHA')
    repo = os.environ['GITHUB_REPOSITORY']
    sha = api(f'repos/{repo}/git/ref/heads/{quote(branch, safe="")}')['object']['sha']
    if sha != expected:
        raise ValueError('Source branch moved; inspect its current changes and retry with its new SHA')
    return sha


def bump(kind):
    repo = os.environ['GITHUB_REPOSITORY']
    # Reuse any existing release-preparation PR, even if main has advanced.
    prs = api(f'repos/{repo}/pulls?state=open&base=main&per_page=100')
    pending = [p for p in prs if p['head']['repo'] and p['head']['repo']['full_name'] == repo
               and p['head']['ref'].startswith('automation/release-')]
    if pending:
        with open(os.environ['GITHUB_STEP_SUMMARY'], 'a') as file:
            file.write(f'Release PR already open: {pending[0]["html_url"]}\n')
        output(proceed='false')
        return
    path = Path('pubspec.yaml')
    old = read_version(path.read_text())
    new = old.bump(kind)
    sha = run('git', 'rev-parse', 'HEAD')
    resolve('main', sha)
    branch = f'automation/release-{new.name}'
    path.write_text(re.sub(r'^version:.*$', f'version: {new}', path.read_text(), flags=re.MULTILINE))
    subprocess.run(['git', 'add', '--', 'pubspec.yaml'], check=True)
    subprocess.run(['gh', 'auth', 'setup-git'], check=True)
    remote = run('git', 'ls-remote', '--heads', 'origin', f'refs/heads/{branch}')
    if remote:
        # A previous run may have pushed successfully and failed while opening the PR.
        subprocess.run(['git', 'fetch', 'origin', f'refs/heads/{branch}'], check=True)
        if run('git', 'diff', 'FETCH_HEAD', '--', 'pubspec.yaml') or run('git', 'diff', '--name-only', sha, 'FETCH_HEAD', '--', '.', ':!pubspec.yaml'):
            raise ValueError('Existing release branch differs; review it manually')
    output(proceed='true', branch=branch, version=new.name, old=str(old), new=str(new))


def prepare_goldens(branch, sha, directory):
    resolve(branch, sha)
    if run('git', 'rev-parse', 'HEAD') != sha:
        raise ValueError('Writer checkout does not match generated source SHA')
    root = Path(directory)
    manifest = json.loads((root / 'source.json').read_text())
    if manifest != {'branch': branch, 'sha': sha}:
        raise ValueError('Golden artifact source mismatch')
    source = root / 'linux'
    files = sorted(source.rglob('*'))
    if source.is_symlink() or any(p.is_symlink() for p in files):
        raise ValueError('Baseline artifact cannot contain symlinks')
    pngs = [p for p in files if p.is_file()]
    if not pngs or any(p.is_symlink() or p.suffix != '.png' or not p.read_bytes().startswith(b'\x89PNG\r\n\x1a\n') for p in pngs):
        raise ValueError('Artifact must contain only regular PNG baselines')
    destination = Path('test/visual/goldens/linux')
    if destination.exists():
        shutil.rmtree(destination)
    shutil.copytree(source, destination)
    subprocess.run(['git', 'add', '--', str(destination)], check=True)
    if not run('git', 'diff', '--cached', '--name-only'):
        with open(os.environ['GITHUB_STEP_SUMMARY'], 'a') as file:
            file.write('No golden baseline changes.\n')
        output(proceed='false')
        return
    update = f'automation/goldens-{sha[:12]}'
    subprocess.run(['gh', 'auth', 'setup-git'], check=True)
    remote = run('git', 'ls-remote', '--heads', 'origin', f'refs/heads/{update}')
    if remote:
        subprocess.run(['git', 'fetch', 'origin', f'refs/heads/{update}'], check=True)
        if run('git', 'diff', 'FETCH_HEAD', '--', str(destination)) or run('git', 'diff', '--name-only', sha, 'FETCH_HEAD', '--', '.', ':!test/visual/goldens/linux'):
            raise ValueError('Existing golden branch differs; refusing to overwrite it')
    # A named base prevents create-pull-request from rebasing a detached checkout
    # onto a newer remote head after we have validated the generated source SHA.
    subprocess.run(['git', 'checkout', '-B', branch, sha], check=True)
    subprocess.run(['git', 'update-ref', f'refs/remotes/origin/{branch}', sha], check=True)
    output(proceed='true', branch=update)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('command', choices=['resolve', 'bump', 'goldens'])
    parser.add_argument('--source', default='.')
    parser.add_argument('--branch', default='main')
    parser.add_argument('--sha')
    parser.add_argument('--kind', choices=['patch', 'minor', 'major'], default='patch')
    parser.add_argument('--directory')
    args = parser.parse_args()
    os.chdir(args.source)
    if args.command == 'resolve':
        output(sha=resolve(args.branch, args.sha))
    elif args.command == 'bump':
        bump(args.kind)
    else:
        prepare_goldens(args.branch, args.sha, args.directory)
