"""Packaging guard tests; not a substitute for an actual Xcode build."""

import json
import io
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import tempfile
import unittest
from contextlib import redirect_stdout
from unittest.mock import patch

from configure_ios_firebase import configure, main


class IosFirebaseSettingsTest(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.source = self.root / "ios/Runner/GoogleService-Info.plist"
        self.source.parent.mkdir(parents=True)
        self.target = self.root / "ios/Flutter/Firebase.xcconfig"
        self.settings = {
            "BUNDLE_ID": "cat.fiveguys.aprop",
            "CLIENT_ID": "123-test.apps.googleusercontent.com",
            "REVERSED_CLIENT_ID": "com.googleusercontent.apps.123-test",
        }
        self.write_settings()

    def write_settings(self):
        self.source.write_bytes(plistlib.dumps(self.settings))

    def write_maps(self, content):
        maps = self.root / "ios/Flutter/Maps.xcconfig"
        maps.parent.mkdir(parents=True, exist_ok=True)
        maps.write_text(content)

    def test_derives_oauth_settings_and_replaces_outdated_values(self):
        configure(self.root)
        content = self.target.read_text()
        self.assertIn("GOOGLE_IOS_CLIENT_ID = " + self.settings["CLIENT_ID"], content)
        self.assertIn("GOOGLE_REVERSED_CLIENT_ID = " + self.settings["REVERSED_CLIENT_ID"], content)
        self.target.write_text("outdated")
        configure(self.root)
        self.assertEqual(self.target.read_text(), content)

    def test_rejects_another_bundle_without_writing_settings(self):
        self.settings["BUNDLE_ID"] = "other.app"
        self.write_settings()
        with self.assertRaisesRegex(ValueError, "bundle"):
            configure(self.root)
        self.assertFalse(self.target.exists())

    def test_rejects_invalid_clients_without_writing_settings(self):
        for value in (42, "", "bad-client", "id.apps.googleusercontent.com\nINJECTED = value"):
            with self.subTest(value=value):
                self.settings["CLIENT_ID"] = value
                self.write_settings()
                with self.assertRaisesRegex(ValueError, "OAuth client"):
                    configure(self.root)
                self.assertFalse(self.target.exists())

    def test_rejects_a_mismatched_callback_scheme(self):
        self.settings["REVERSED_CLIENT_ID"] = "com.googleusercontent.apps.other"
        self.write_settings()
        with self.assertRaisesRegex(ValueError, "reversed OAuth"):
            configure(self.root)
        self.assertFalse(self.target.exists())

    def test_requires_a_maps_file_when_exporting(self):
        with self.assertRaisesRegex(ValueError, "Maps key"):
            configure(self.root, require_maps=True)
        self.assertFalse(self.target.exists())

    def test_rejects_blank_quoted_and_injected_maps_values(self):
        for content in ("", "GOOGLE_MAPS_API_KEY =\n", 'GOOGLE_MAPS_API_KEY = "quoted"\n',
                        "GOOGLE_MAPS_API_KEY = key // unexpected suffix\n"):
            with self.subTest(content=content):
                self.write_maps(content)
                with self.assertRaisesRegex(ValueError, "Maps key"):
                    configure(self.root, require_maps=True)
                self.assertFalse(self.target.exists())

    def test_cli_writes_settings_without_printing_credentials(self):
        self.write_maps("GOOGLE_MAPS_API_KEY = test-only\n")
        output = io.StringIO()
        with patch("sys.argv", ["configure_ios_firebase.py", "--require-maps"]), redirect_stdout(output):
            main(self.root)
        self.assertTrue(self.target.exists())
        self.assertIn("settings generated", output.getvalue())
        self.assertNotIn(self.settings["CLIENT_ID"], output.getvalue())
        self.assertNotIn("test-only", output.getvalue())

    def test_cli_reports_missing_file_as_a_setup_failure(self):
        self.source.unlink()
        with patch("sys.argv", ["configure_ios_firebase.py"]):
            with self.assertRaisesRegex(SystemExit, "iOS Firebase setup failed"):
                main(self.root)

    def test_cli_reports_malformed_plist_as_a_setup_failure(self):
        self.source.write_text("not a plist")
        with patch("sys.argv", ["configure_ios_firebase.py"]):
            with self.assertRaisesRegex(SystemExit, "iOS Firebase setup failed"):
                main(self.root)

    def test_cli_reports_invalid_configuration_as_a_setup_failure(self):
        self.settings["BUNDLE_ID"] = "other.app"
        self.write_settings()
        with patch("sys.argv", ["configure_ios_firebase.py"]):
            with self.assertRaisesRegex(SystemExit, "iOS Firebase setup failed"):
                main(self.root)


class IosBuildTest(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        (self.root / "tool").mkdir()
        (self.root / "lib").mkdir()
        (self.root / "lib/firebase_options.dart").touch()
        shutil.copyfile(Path(__file__).with_name("build_ios.sh"), self.root / "tool/build_ios.sh")
        shutil.copyfile(Path(__file__).with_name("configure_ios_firebase.py"),
                        self.root / "tool/configure_ios_firebase.py")
        firebase = self.root / "ios/Runner/GoogleService-Info.plist"
        firebase.parent.mkdir(parents=True)
        firebase.write_bytes(plistlib.dumps({
            "BUNDLE_ID": "cat.fiveguys.aprop",
            "CLIENT_ID": "123-test.apps.googleusercontent.com",
            "REVERSED_CLIENT_ID": "com.googleusercontent.apps.123-test",
        }))
        (self.root / "ios/Flutter").mkdir()
        (self.root / "ios/Flutter/Maps.xcconfig").write_text("GOOGLE_MAPS_API_KEY = test-only\n")
        self.bin = self.root / "bin"
        self.bin.mkdir()
        self.log = self.root / "commands.jsonl"
        self.options = self.root / "ExportOptions.plist"
        self.options.write_bytes(plistlib.dumps({"destination": "export"}))
        stub = self.bin / "stub"
        stub.write_text(
            "#!/usr/bin/env python3\n"
            "import json, os, pathlib, sys, zipfile\n"
            "tool = pathlib.Path(sys.argv[0]).name\n"
            "with open(os.environ['COMMAND_LOG'], 'a') as log:\n"
            "    log.write(json.dumps([tool, *sys.argv[1:]]) + '\\n')\n"
            "if tool == 'uname': print(os.environ.get('TEST_OS', 'Darwin'))\n"
            "if tool == 'xcodebuild' and os.environ.get('NO_XCODE'): sys.exit(1)\n"
            "if tool == 'flutter' and sys.argv[1:3] == ['build', 'ipa']:\n"
            "    if os.environ.get('BUILD_FAILURE'): sys.exit(9)\n"
            "    if '--no-codesign' not in sys.argv and not os.environ.get('NO_EXPORT'):\n"
            "        target = pathlib.Path('build/ios/ipa/AProp.ipa')\n"
            "        target.parent.mkdir(parents=True, exist_ok=True)\n"
            "        if os.environ.get('BAD_IPA'): target.write_text('broken')\n"
            "        else:\n"
            "            with zipfile.ZipFile(target, 'w') as archive:\n"
            "                archive.writestr('Payload/Runner.app/Info.plist', 'test fixture')\n"
        )
        stub.chmod(0o755)
        for name in ("uname", "xcodebuild", "xcrun", "flutter"):
            (self.bin / name).symlink_to(stub)
        self.env = dict(os.environ, PATH=f"{self.bin}:{os.environ['PATH']}",
                        FLUTTER_BIN=str(self.bin / "flutter"), COMMAND_LOG=str(self.log))

    def run_build(self, *args, **env):
        return subprocess.run(
            ["sh", "tool/build_ios.sh", *args], cwd=self.root,
            env=dict(self.env, **env), text=True, capture_output=True, check=False,
        )

    def commands(self):
        return [json.loads(line) for line in self.log.read_text().splitlines()]

    def test_check_does_not_build_or_claim_an_ipa(self):
        result = self.run_build("check")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse(any(c[0] == "flutter" for c in self.commands()))
        self.assertIn("does not validate", result.stdout)

    def test_missing_xcode_stops_before_flutter(self):
        result = self.run_build("ipa", str(self.options), NO_XCODE="1")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("full Xcode", result.stderr)
        self.assertFalse(any(c[0] == "flutter" for c in self.commands()))

    def test_non_macos_stops_before_xcode(self):
        result = self.run_build("check", TEST_OS="Linux")
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.commands(), [["uname", "-s"]])

    def test_invalid_export_options_stops_before_build(self):
        self.options.write_text("not a plist")
        result = self.run_build("ipa", str(self.options))
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(any(c[0] == "flutter" for c in self.commands()))

    def test_upload_destination_stops_before_build(self):
        self.options.write_bytes(plistlib.dumps({"destination": "upload"}))
        result = self.run_build("ipa", str(self.options))
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("never upload", result.stderr)
        self.assertFalse(any(c[0] == "flutter" for c in self.commands()))

    def test_archive_is_explicitly_not_an_ipa(self):
        result = self.run_build("archive")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("No installable IPA", result.stdout)
        self.assertIn(["flutter", "build", "ipa", "--release", "--no-codesign"], self.commands())

    def test_missing_native_configuration_stops_before_flutter(self):
        (self.root / "ios/Runner/GoogleService-Info.plist").unlink()
        result = self.run_build("archive")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("iOS Firebase setup failed", result.stderr)
        self.assertFalse(any(c[0] == "flutter" for c in self.commands()))

    def test_signed_export_requires_the_maps_key(self):
        (self.root / "ios/Flutter/Maps.xcconfig").write_text("GOOGLE_MAPS_API_KEY =\n")
        result = self.run_build("ipa", str(self.options))
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Configure the iOS Maps key", result.stderr)
        self.assertFalse(any(c[0] == "flutter" for c in self.commands()))

    def test_wrong_bundle_cannot_generate_native_settings(self):
        target = self.root / "ios/Runner/GoogleService-Info.plist"
        settings = plistlib.loads(target.read_bytes())
        settings["BUNDLE_ID"] = "other.app"
        target.write_bytes(plistlib.dumps(settings))
        result = self.run_build("archive")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse((self.root / "ios/Flutter/Firebase.xcconfig").exists())

    def test_bad_oauth_value_cannot_inject_xcode_settings(self):
        target = self.root / "ios/Runner/GoogleService-Info.plist"
        settings = plistlib.loads(target.read_bytes())
        settings["CLIENT_ID"] = "123-test.apps.googleusercontent.com\nINJECTED = value"
        target.write_bytes(plistlib.dumps(settings))
        result = self.run_build("archive")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse((self.root / "ios/Flutter/Firebase.xcconfig").exists())

    def test_failed_build_propagates_exit_code(self):
        result = self.run_build("ipa", str(self.options), BUILD_FAILURE="1")
        self.assertEqual(result.returncode, 9)
        self.assertNotIn("IPA exported:", result.stdout)

    def test_export_failure_cannot_reuse_an_old_ipa(self):
        stale = self.root / "build/ios/ipa/old.ipa"
        stale.parent.mkdir(parents=True)
        stale.write_bytes(b"old artifact")
        os.utime(stale, (1, 1))
        result = self.run_build("ipa", str(self.options), NO_EXPORT="1")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("No new IPA", result.stderr)

    def test_corrupt_new_ipa_is_not_success(self):
        result = self.run_build("ipa", str(self.options), BAD_IPA="1")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("not a valid ZIP", result.stderr)

    def test_new_zip_is_exported_without_claiming_device_validation(self):
        result = self.run_build("ipa", str(self.options))
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("IPA exported:", result.stdout)
        self.assertIn("functional validation are still required", result.stdout)
        self.assertIn(["flutter", "build", "ipa", "--release",
                       f"--export-options-plist={self.options}"], self.commands())


if __name__ == "__main__":
    unittest.main()
