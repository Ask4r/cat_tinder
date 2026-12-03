"""Certificate identity checks across Android build-tools output formats."""
import unittest

from verify_apk import verify_certificate


class CertificateTests(unittest.TestCase):
    digest = 'ab' * 32

    def test_accepts_legacy_and_scheme_specific_signers(self):
        for labels in [('Signer #1',), ('V2 Signer:',),
                       ('V2 Signer:', 'V3.0 Signer:'),
                       ('Signer (minSdkVersion=24, maxSdkVersion=32)',)]:
            with self.subTest(labels=labels):
                output = '\n'.join(f'{label} certificate SHA-256 digest: {self.digest}'
                                   for label in labels)
                verify_certificate(output, ':'.join(['AB'] * 32))

    def test_rejects_wrong_or_additional_certificate(self):
        for digests in [('cd' * 32,), (self.digest, 'cd' * 32)]:
            with self.subTest(digests=digests), self.assertRaisesRegex(ValueError, 'does not match'):
                verify_certificate('\n'.join(
                    f'V2 Signer: certificate SHA-256 digest: {d}' for d in digests), self.digest)

    def test_distinguishes_unrecognized_output_from_mismatched_certificate(self):
        with self.assertRaisesRegex(ValueError, 'Could not parse'):
            verify_certificate('No recognized certificate output', self.digest)

    def test_source_stamp_is_not_an_apk_signing_identity(self):
        stamp = f'Source Stamp Signer certificate SHA-256 digest: {"cd" * 32}'
        verify_certificate(f'V2 Signer: certificate SHA-256 digest: {self.digest}\n{stamp}', self.digest)
        with self.assertRaisesRegex(ValueError, 'Could not parse'):
            verify_certificate(stamp, self.digest)


if __name__ == '__main__':
    unittest.main()
