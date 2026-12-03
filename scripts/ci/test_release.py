import unittest
from release import Version, plan_release


class ReleaseTests(unittest.TestCase):
    def test_bumps_increment_android_build(self):
        version = Version.parse('1.2.3+7')
        self.assertEqual(str(version.bump('patch')), '1.2.4+8')
        self.assertEqual(str(version.bump('minor')), '1.3.0+8')
        self.assertEqual(str(version.bump('major')), '2.0.0+8')

    def test_version_format_and_android_limit(self):
        for invalid in ['1.2.3', 'v1.2.3+4', '1.2.3-rc.1+4', '01.2.3+4', '1.2.3+0', '1.2.3+2100000001']:
            with self.subTest(invalid=invalid), self.assertRaises(ValueError):
                Version.parse(invalid)

    def test_new_release_requires_both_increases(self):
        old = Version.parse('1.2.3+7')
        self.assertEqual(plan_release(Version.parse('1.2.4+8'), [(old, 'abc')], 'def'), 'build')
        for value in ['1.2.2+8', '1.2.4+7', '1.2.3+8']:
            with self.subTest(value=value), self.assertRaises(ValueError):
                plan_release(Version.parse(value), [(old, 'abc')], 'def')

    def test_existing_version_skips_later_commits_and_resumes_same_sha(self):
        version = Version.parse('1.2.3+7')
        self.assertEqual(plan_release(version, [(version, 'abc')], 'def'), 'skip')
        self.assertEqual(plan_release(version, [(version, 'abc')], 'abc'), 'resume')
        self.assertEqual(plan_release(version, [], 'abc'), 'build')


class PublicationTests(unittest.TestCase):
    def setUp(self):
        import tempfile
        from pathlib import Path
        from unittest.mock import patch
        import json
        import hashlib
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.environment = patch.dict('os.environ', {'GITHUB_REPOSITORY': 'owner/repo',
            'RELEASE_SHA': 'abc', 'GITHUB_STEP_SUMMARY': str(self.root / 'summary'), 'GITHUB_RUN_ID': '42', 'GITHUB_OUTPUT': str(self.root / 'outputs')})
        self.environment.start()
        self.addCleanup(self.environment.stop)
        (self.root / 'pubspec.yaml').write_text('version: 1.2.3+7\n')
        self.apk = self.root / 'cat-tinder-1.2.3.apk'
        self.apk.write_bytes(b'apk fixture')
        (self.root / 'SHA256SUMS').write_text(hashlib.sha256(self.apk.read_bytes()).hexdigest() + '  ' + self.apk.name + '\n')
        (self.root / 'build.json').write_text(json.dumps({'sha': 'abc', 'version': '1.2.3+7'}))

    def test_published_release_and_moved_tag_are_never_modified(self):
        import os
        from unittest.mock import patch
        from release import preflight
        before = os.getcwd()
        os.chdir(self.root)
        self.addCleanup(os.chdir, before)
        with patch('release.run', return_value='abc'), patch('release.api') as api, \
             patch('release.known_versions', return_value=[(Version.parse('1.2.3+7'), 'other')]):
            with self.assertRaisesRegex(ValueError, 'existing release tag'):
                preflight(self.root)
            api.assert_not_called()
        with patch('release.run', return_value='abc'), patch('release.api') as api, \
             patch('release.known_versions', return_value=[(Version.parse('1.2.3+7'), 'abc')]), \
             patch('release.releases', return_value=[{'tag_name': 'v1.2.3', 'draft': False}]):
            with self.assertRaisesRegex(ValueError, 'published release'):
                preflight(self.root)
            api.assert_not_called()

    def test_slower_older_build_cannot_preflight_after_newer_version(self):
        import os
        from unittest.mock import patch
        from release import preflight
        before = os.getcwd()
        os.chdir(self.root)
        self.addCleanup(os.chdir, before)
        with patch('release.run', return_value='abc'), patch('release.api') as api, \
             patch('release.known_versions', return_value=[(Version.parse('1.3.0+8'), 'newer')]), \
             patch('release.releases', return_value=[]), patch('release.subprocess.run'):
            with self.assertRaisesRegex(ValueError, 'version must increase'):
                preflight(self.root)
            api.assert_not_called()

    def test_existing_draft_asset_cannot_be_replaced(self):
        import os
        from unittest.mock import patch
        from release import preflight
        before = os.getcwd()
        os.chdir(self.root)
        self.addCleanup(os.chdir, before)
        with patch('release.run', return_value='abc'), \
             patch('release.known_versions', return_value=[(Version.parse('1.2.3+7'), 'abc')]), \
             patch('release.releases', return_value=[{'id': 1, 'tag_name': 'v1.2.3', 'draft': True}]), \
             patch('release.api', return_value=[{'id': 2, 'name': self.apk.name}]), \
             patch('release.subprocess.check_output', return_value=b'different bytes'), \
             patch('release.subprocess.run') as upload:
            with self.assertRaisesRegex(ValueError, 'refusing replacement'):
                preflight(self.root)
            upload.assert_not_called()

    def test_matching_draft_assets_are_accepted_without_writes(self):
        import os
        from unittest.mock import patch
        from release import preflight
        before = os.getcwd()
        os.chdir(self.root)
        self.addCleanup(os.chdir, before)
        with patch('release.run', return_value='abc'), \
             patch('release.known_versions', return_value=[(Version.parse('1.2.3+7'), 'abc')]), \
             patch('release.releases', return_value=[{'id': 1, 'tag_name': 'v1.2.3', 'draft': True}]), \
             patch('release.api', return_value=[{'id': 2, 'name': self.apk.name}]) as api, \
             patch('release.subprocess.check_output', return_value=self.apk.read_bytes()), \
             patch('release.subprocess.run') as write:
            preflight(self.root)
            write.assert_not_called()
            self.assertTrue(all(len(c.args) == 1 for c in api.call_args_list))
        outputs = (self.root / 'outputs').read_text()
        self.assertIn('existing=true', outputs)
        self.assertIn('tag_exists=true', outputs)


if __name__ == '__main__':
    unittest.main()
