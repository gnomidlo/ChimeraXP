"""Exercise the real offline installer against disposable fake profiles."""
import base64
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT=Path(__file__).resolve().parents[1]

@unittest.skipUnless(os.name=='nt' and shutil.which('powershell.exe'),'Windows PowerShell required')
class WindowsInstallation(unittest.TestCase):
    def install(self, profile, *options):
        return subprocess.run(
            ['powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass',
             '-File', str(ROOT/'installer/ChimeraXP.ps1'), '-Source', 'Local',
             '-ProfileDir', str(profile), *options],
            capture_output=True, timeout=30,
        )

    def test_install_noop_backup_and_foreign_file(self):
        bundle=(ROOT/'plugins/chimera_autoexp/init.lua').read_bytes()
        version=json.loads((ROOT/'manifest.json').read_text('utf-8'))['version']
        with tempfile.TemporaryDirectory(prefix='chimeraxp-install-') as temp:
            profile=Path(temp)
            target=profile/'chimera_wtyczki/chimera_autoexp/init.lua'
            result=self.install(profile);self.assertEqual(result.returncode,0,result.stdout+result.stderr)
            self.assertEqual(target.read_bytes(),bundle)
            stamp=target.stat().st_mtime_ns
            result=self.install(profile);self.assertEqual(result.returncode,0,result.stdout+result.stderr)
            self.assertEqual(target.stat().st_mtime_ns,stamp,'no-op must not replace the file')
            old=bundle.replace(version.encode(),b'0.6.0-beta.2')
            target.write_bytes(old)
            result=self.install(profile);self.assertEqual(result.returncode,0,result.stdout+result.stderr)
            self.assertEqual(target.read_bytes(),bundle)
            self.assertTrue(any(p.read_bytes()==old for p in (profile/'ChimeraXP/backups').glob('*.lua')))
            foreign=b'-- unrelated addon'
            target.write_bytes(foreign)
            result=self.install(profile);self.assertNotEqual(result.returncode,0)
            self.assertEqual(target.read_bytes(),foreign,'unknown code must remain untouched')

    def test_newer_beta_or_stable_requires_explicit_downgrade(self):
        bundle = (ROOT/'plugins/chimera_autoexp/init.lua').read_bytes()
        version = json.loads((ROOT/'manifest.json').read_text('utf-8'))['version']
        version_core, beta = version.split('-beta.')
        for newer in (f'{version_core}-beta.{int(beta) + 1}', version_core):
            with self.subTest(installed=newer), tempfile.TemporaryDirectory(prefix='chimeraxp-downgrade-') as temp:
                profile = Path(temp)
                target = profile/'chimera_wtyczki/chimera_autoexp/init.lua'
                target.parent.mkdir(parents=True)
                newer_code = bundle.replace(version.encode(), newer.encode())
                target.write_bytes(newer_code)

                refused = self.install(profile)
                self.assertNotEqual(refused.returncode, 0)
                self.assertIn(b'-AllowDowngrade', refused.stdout)
                self.assertEqual(target.read_bytes(), newer_code)
                backups = profile/'ChimeraXP/backups'
                self.assertFalse(backups.exists())

                allowed = self.install(profile, '-AllowDowngrade')
                self.assertEqual(allowed.returncode, 0, allowed.stdout+allowed.stderr)
                self.assertEqual(target.read_bytes(), bundle)
                self.assertEqual([backup.read_bytes() for backup in backups.glob('*.lua')], [newer_code])

    def test_github_install_from_one_commit(self):
        manifest = (ROOT/'manifest.json').read_bytes()
        bundle = (ROOT/'plugins/chimera_autoexp/init.lua').read_bytes()
        with tempfile.TemporaryDirectory(prefix='chimeraxp-github-') as temp:
            fixture = Path(temp)
            profile = fixture/'profile'
            profile.mkdir()
            (fixture/'manifest.b64').write_bytes(base64.b64encode(manifest))
            (fixture/'plugin.b64').write_bytes(base64.b64encode(bundle))
            runner = fixture/'mock-github.ps1'
            runner.write_text(r'''
function gh {
    $global:LASTEXITCODE = 0
    if ($args[0] -eq 'auth' -and $args[1] -eq 'status') { return }
    if ($args[0] -ne 'api') { throw ('Unexpected gh arguments: ' + ($args -join ' ')) }
    $repo = 'repos/gnomidlo/ChimeraXP'
    $commit = 'a' * 40
    $endpoint = $args[1]
    if ($endpoint -eq "$repo/git/ref/heads/main") { return $commit }
    if ($endpoint -eq "$repo/contents/manifest.json`?ref=$commit") {
        return [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'manifest.b64'))
    }
    if ($endpoint -eq "$repo/contents/plugins/chimera_autoexp/init.lua`?ref=$commit") {
        return [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'plugin.b64'))
    }
    throw "Unexpected gh endpoint: $endpoint"
}
& $env:CXP_TEST_INSTALLER -Source GitHub -ProfileDir (Join-Path $PSScriptRoot 'profile')
exit $LASTEXITCODE
''', encoding='utf-8')
            result = subprocess.run(
                ['powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', str(runner)],
                env={**os.environ, 'CXP_TEST_INSTALLER': str(ROOT/'installer/ChimeraXP.ps1')},
                capture_output=True, timeout=30,
            )
            self.assertEqual(result.returncode, 0, result.stdout+result.stderr)
            self.assertEqual((profile/'chimera_wtyczki/chimera_autoexp/init.lua').read_bytes(), bundle)

if __name__=='__main__':
    unittest.main()
