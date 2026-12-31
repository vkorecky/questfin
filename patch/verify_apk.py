#!/usr/bin/env python3
"""Static checks on the APK that would be shipped. Exits non-zero on any failure.

Usage: verify_apk.py <apk> <expected-version-name> <expected-version-code>
Env:   ANDROID_HOME (build-tools), EXPECTED_CERT_SHA256 (optional pin of the signing cert)
"""
import glob
import os
import re
import subprocess
import sys

apk, version_name, version_code = sys.argv[1], sys.argv[2], sys.argv[3]
bt = sorted(glob.glob(os.path.join(os.environ["ANDROID_HOME"], "build-tools", "*")))[-1]


def run(*cmd):
    return subprocess.run(cmd, check=True, capture_output=True, text=True).stdout


badging = run(f"{bt}/aapt2", "dump", "badging", apk)
tree = run(f"{bt}/aapt2", "dump", "xmltree", "--file", "AndroidManifest.xml", apk)
certs = run(f"{bt}/apksigner", "verify", "--verbose", "--print-certs", apk)

errors = []


def need(cond, msg):
    if not cond:
        errors.append(msg)


need(re.search(r"package: name='org\.korecky\.questfin' versionCode='%s' versionName='%s'" % (version_code, re.escape(version_name)), badging),
     "package name / versionCode / versionName not as expected")
need("application-label:'Questfin'" in badging, "app label is not Questfin")
abis = re.search(r"native-code: ([^\n]*)", badging)
need(abis and abis.group(1).split() == ["'arm64-v8a'"], f"native code must be arm64-v8a only, got {abis and abis.group(1)}")
need("resizeableActivity" in tree and re.search(r'resizeableActivity.*true', tree), "resizeableActivity=true missing")
need("com.oculus.supportedDevices" in tree and "quest3" in tree, "com.oculus.supportedDevices missing")
need("minWidth" in tree and "defaultWidth" in tree, "activity <layout> missing")
need(len(re.findall(r"resizeableActivity", tree)) == 1, "resizeableActivity present more than once")
need(certs.startswith("Verifies"), "APK signature does not verify")  # apksigner also exits non-zero
sha = re.search(r"certificate SHA-256 digest: ([0-9a-f]+)", certs)
need(sha, "cannot read signing certificate")
pin = os.environ.get("EXPECTED_CERT_SHA256", "").strip().lower()
if pin:
    need(sha and sha.group(1) == pin, f"signing certificate {sha and sha.group(1)} != pinned {pin}")
need("Android Debug" not in certs, "signed with a debug key")

if errors:
    print("apksigner output was:\n" + certs)
    print("VERIFY FAILED:\n - " + "\n - ".join(errors))
    sys.exit(1)
print(f"verify ok: {apk} cert={sha.group(1)}")
