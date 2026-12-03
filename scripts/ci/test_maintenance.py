"""Maintenance handoff preserves the source used to generate golden artifacts."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import maintenance


class GoldenHandoffTests(unittest.TestCase):
    def test_action_receives_named_branch_at_exact_generated_source(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            before = Path.cwd()
            os.chdir(root)
            self.addCleanup(os.chdir, before)
            subprocess.run(['git', 'init', '-q', '-b', 'feature'], check=True)
            (root / 'README').write_text('source')
            subprocess.run(['git', 'add', '.'], check=True)
            subprocess.run(['git', '-c', 'user.name=Test', '-c', 'user.email=test@example.com',
                            'commit', '-qm', 'source'], check=True)
            sha = maintenance.run('git', 'rev-parse', 'HEAD')
            subprocess.run(['git', 'checkout', '--detach', '-q', sha], check=True)
            artifact = root / 'artifact'
            (artifact / 'linux').mkdir(parents=True)
            (artifact / 'linux' / 'sample.png').write_bytes(b'\x89PNG\r\n\x1a\nfixture')
            (artifact / 'source.json').write_text(json.dumps({'branch': 'feature', 'sha': sha}))
            real_run = maintenance.run
            real_subprocess_run = subprocess.run

            def command(*args, **kwargs):
                if args[:2] == ('git', 'ls-remote'):
                    return ''
                return real_run(*args, **kwargs)

            def execute(args, **kwargs):
                if args[:3] == ['gh', 'auth', 'setup-git']:
                    return subprocess.CompletedProcess(args, 0)
                return real_subprocess_run(args, **kwargs)

            with patch.dict(os.environ, {'GITHUB_REPOSITORY': 'owner/repo',
                                         'GITHUB_OUTPUT': str(root / 'outputs')}), \
                 patch('maintenance.api', return_value={'object': {'sha': sha}}), \
                 patch('maintenance.run', side_effect=command), \
                 patch('maintenance.subprocess.run', side_effect=execute):
                maintenance.prepare_goldens('feature', sha, artifact)
            self.assertEqual(real_run('git', 'symbolic-ref', '--short', 'HEAD'), 'feature')
            self.assertEqual(real_run('git', 'rev-parse', 'HEAD'), sha)
            self.assertEqual(real_run('git', 'rev-parse', 'refs/remotes/origin/feature'), sha)
            self.assertEqual(real_run('git', 'diff', '--cached', '--name-only'),
                             'test/visual/goldens/linux/sample.png')
            self.assertIn('proceed=true', (root / 'outputs').read_text())


if __name__ == '__main__':
    unittest.main()
