"""Makes a one-off App Store signing certificate and profile with the App Store
Connect API key, so a build needs no registered device and no Mac. The
certificate is deleted again at the end of every run."""
import base64, json, os, subprocess, sys, time, urllib.request
import jwt  # PyJWT

KEY_ID, ISSUER, TEAM = os.environ["KEY_ID"], os.environ["ISSUER_ID"], os.environ["TEAM"]
KEY = open(os.environ["KEY_FILE"]).read()
BUNDLE = "ae.askvi.app"
TMP = os.environ["RUNNER_TEMP"]
STATE = os.path.join(TMP, "sign-state.json")


def call(method, path, body=None):
    token = jwt.encode({"iss": ISSUER, "iat": int(time.time()), "exp": int(time.time()) + 900,
                        "aud": "appstoreconnect-v1"}, KEY, algorithm="ES256",
                       headers={"kid": KEY_ID, "typ": "JWT"})
    req = urllib.request.Request("https://api.appstoreconnect.apple.com" + path,
                                 data=json.dumps(body).encode() if body else None, method=method,
                                 headers={"Authorization": "Bearer " + token, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req) as r:
            raw = r.read()
            return json.loads(raw) if raw else {}
    except urllib.error.HTTPError as e:
        print(e.read().decode(), file=sys.stderr)
        raise


def sh(*a, **k):
    subprocess.run(a, check=True, **k)


def setup():
    name = "AskVi CI %d" % int(time.time())
    sh("/usr/bin/openssl", "req", "-new", "-newkey", "rsa:2048", "-nodes", "-keyout", TMP + "/dist.key",
       "-out", TMP + "/dist.csr", "-subj", "/CN=AskVi CI/O=AskVi/C=AE")
    csr = open(TMP + "/dist.csr").read()
    cert = call("POST", "/v1/certificates", {"data": {"type": "certificates", "attributes": {
        "certificateType": "IOS_DISTRIBUTION", "csrContent": csr}}})["data"]
    open(TMP + "/dist.cer", "wb").write(base64.b64decode(cert["attributes"]["certificateContent"]))
    state = {"cert": cert["id"]}
    json.dump(state, open(STATE, "w"))
    bid = call("GET", "/v1/bundleIds?filter[identifier]=%s&filter[platform]=IOS" % BUNDLE)["data"]
    bid = [b for b in bid if b["attributes"]["identifier"] == BUNDLE][0]["id"]
    prof = call("POST", "/v1/profiles", {"data": {"type": "profiles", "attributes": {
        "name": name, "profileType": "IOS_APP_STORE"}, "relationships": {
        "bundleId": {"data": {"type": "bundleIds", "id": bid}},
        "certificates": {"data": [{"type": "certificates", "id": cert["id"]}]}}}})["data"]
    state["profile"] = prof["id"]
    json.dump(state, open(STATE, "w"))
    dest = os.path.expanduser("~/Library/MobileDevice/Provisioning Profiles")
    os.makedirs(dest, exist_ok=True)
    open("%s/%s.mobileprovision" % (dest, prof["attributes"]["uuid"]), "wb").write(
        base64.b64decode(prof["attributes"]["profileContent"]))
    # keychain
    kc, pw = TMP + "/ci.keychain-db", "ci-" + str(time.time())
    sh("/usr/bin/openssl", "x509", "-inform", "der", "-in", TMP + "/dist.cer", "-out", TMP + "/dist.pem")
    sh("/usr/bin/openssl", "pkcs12", "-export", "-inkey", TMP + "/dist.key", "-in", TMP + "/dist.pem",
       "-out", TMP + "/dist.p12", "-passout", "pass:" + pw)
    sh("security", "create-keychain", "-p", pw, kc)
    sh("security", "set-keychain-settings", "-lut", "3600", kc)
    sh("security", "unlock-keychain", "-p", pw, kc)
    sh("security", "import", TMP + "/dist.p12", "-k", kc, "-P", pw, "-T", "/usr/bin/codesign", "-T", "/usr/bin/xcodebuild")
    sh("security", "set-key-partition-list", "-S", "apple-tool:,apple:,codesign:", "-s", "-k", pw, kc)
    sh("security", "list-keychains", "-d", "user", "-s", kc, "login.keychain-db")
    for f in ("dist.key", "dist.p12", "dist.pem"):
        os.remove(TMP + "/" + f)
    with open(os.environ["GITHUB_ENV"], "a") as e:
        e.write("PROFILE_NAME=%s\n" % name)


def cleanup():
    if not os.path.exists(STATE):
        return
    s = json.load(open(STATE))
    for kind, path in (("profile", "/v1/profiles/"), ("cert", "/v1/certificates/")):
        if s.get(kind):
            try:
                call("DELETE", path + s[kind])
            except Exception as e:
                print("could not delete", kind, e)


{"setup": setup, "cleanup": cleanup}[sys.argv[1]]()
