#!/usr/bin/env python3
# Alert shipper of the API host. host/install.sh installs this file as /usr/local/sbin/shrincs-alert-shipper and
# shrincs-alert-shipper.service runs it (infra/host/README.md, "API worker and shutdown alarms").
#
# It follows the journal and sends ONLY fixed strings to CloudWatch Logs, through the egress proxy:
# - one of six "ALERT <name>" markers when shrincs-api.service prints a line that starts with it. What follows the
#   marker on that line (stage, error, identifiers) stays on the host;
# - "HEARTBEAT api-alert-shipper" every five minutes. A heartbeat goes the way of an ALERT line: this program prints
#   it, journald stores it, the follower below reads it back, and only then is it sent. So a heartbeat in CloudWatch
#   shows that the journal can be read, that the loop runs, and that the instance role, the proxy and the log group
#   accept events. The alarm on a missing heartbeat is infra/modules/observability/api-shipper-heartbeat.tf.
# Python standard library only; the credentials are the instance role's, from IMDSv2.
import datetime, hashlib, hmac, json, os, re, subprocess, sys, threading, time, urllib.error, urllib.request

REGION = os.environ["AWS_REGION"]
LOG_GROUP = os.environ["ALERT_LOG_GROUP"]  # the unit sets it
CURSOR_FILE = os.environ.get("CURSOR_FILE", "/var/lib/shrincs-alert-shipper/cursor")
ALERT_RE = re.compile(r"^ALERT (?P<marker>api-worker-failed|api-shutdown-failed|content-sync-failed|bug-report-record-failed|auto-review-failed|auto-review-budget-exhausted)(?:[ :]|$)")
HEARTBEAT = "HEARTBEAT api-alert-shipper"
HEARTBEAT_SECONDS = 300
RETRY_SECONDS_MAX = 30
API_UNIT = "shrincs-api.service"
OWN_UNIT = "shrincs-alert-shipper.service"
IMDS = "http://169.254.169.254"
HOST = f"logs.{REGION}.amazonaws.com"
ENDPOINT = f"https://{HOST}/"
DIRECT = urllib.request.build_opener(urllib.request.ProxyHandler({}))


class AwsError(Exception):
    def __init__(self, op, status, kind):
        super().__init__(f"{op}: HTTP {status} {kind}".rstrip())
        self.kind = kind


def say(text):
    print(f"shrincs-alert-shipper: {text}", file=sys.stderr, flush=True)


def imds_get(path, token):
    req = urllib.request.Request(f"{IMDS}{path}", headers={"x-aws-ec2-metadata-token": token})
    with DIRECT.open(req, timeout=5) as r:
        return r.read().decode("utf-8").strip()


def imds_token():
    req = urllib.request.Request(
        f"{IMDS}/latest/api/token",
        method="PUT",
        headers={"x-aws-ec2-metadata-token-ttl-seconds": "300"},
    )
    with DIRECT.open(req, timeout=5) as r:
        return r.read().decode("utf-8").strip()


def get_creds_and_id():
    tok = imds_token()
    iid = imds_get("/latest/meta-data/instance-id", tok)
    role = imds_get("/latest/meta-data/iam/security-credentials/", tok).splitlines()[0].strip()
    creds = json.loads(imds_get(f"/latest/meta-data/iam/security-credentials/{role}", tok))
    return iid, creds["AccessKeyId"], creds["SecretAccessKey"], creds["Token"]


def sign_key(secret, datestamp, region, service):
    k = ("AWS4" + secret).encode("utf-8")
    for part in (datestamp, region, service, "aws4_request"):
        k = hmac.new(k, part.encode("utf-8"), hashlib.sha256).digest()
    return k


def signed_headers(op, body, creds, now):
    """SigV4 headers of one CloudWatch Logs call (JSON 1.1). scripts/test/host-alert-shipper.test.ts compares them with infra/host/src/sigv4.ts."""
    ak, sk, st = creds
    amz_date = now.strftime("%Y%m%dT%H%M%SZ")
    date_stamp = now.strftime("%Y%m%d")
    payload_hash = hashlib.sha256(body).hexdigest()
    headers = {
        "content-type": "application/x-amz-json-1.1",
        "host": HOST,
        "x-amz-date": amz_date,
        "x-amz-security-token": st,
        "x-amz-target": f"Logs_20140328.{op}",
    }
    signed_h = ";".join(sorted(headers))
    canon_h = "".join(f"{k}:{headers[k]}\n" for k in sorted(headers))
    creq = f"POST\n/\n\n{canon_h}\n{signed_h}\n{payload_hash}"
    scope = f"{date_stamp}/{REGION}/logs/aws4_request"
    sts = f"AWS4-HMAC-SHA256\n{amz_date}\n{scope}\n{hashlib.sha256(creq.encode()).hexdigest()}"
    sig = hmac.new(sign_key(sk, date_stamp, REGION, "logs"), sts.encode(), hashlib.sha256).hexdigest()
    headers["Authorization"] = f"AWS4-HMAC-SHA256 Credential={ak}/{scope}, SignedHeaders={signed_h}, Signature={sig}"
    return headers


def cw_call(op, payload, creds):
    body = json.dumps(payload, separators=(",", ":")).encode("utf-8")
    headers = signed_headers(op, body, creds, datetime.datetime.now(datetime.timezone.utc))
    req = urllib.request.Request(ENDPOINT, data=body, headers=headers, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=15) as r:
            return json.loads(r.read().decode("utf-8") or "{}")
    except urllib.error.HTTPError as e:
        # The name of the error only, e.g. ResourceAlreadyExistsException. The message of AWS is not needed and not printed.
        try:
            kind = str(json.loads(e.read().decode("utf-8")).get("__type", "")).rsplit("#", 1)[-1]
        except Exception:
            kind = ""
        raise AwsError(op, e.code, kind) from None


STREAM = None  # the log stream that this process has created or found


def ship_marker(marker):
    global STREAM
    iid, ak, sk, st = get_creds_and_id()
    stream = f"journal-{iid}"
    creds = (ak, sk, st)
    for last in (False, True):
        if STREAM != stream:
            try:
                cw_call("CreateLogStream", {"logGroupName": LOG_GROUP, "logStreamName": stream}, creds)
            except AwsError as e:
                if e.kind != "ResourceAlreadyExistsException":
                    raise
            STREAM = stream
        try:
            out = cw_call("PutLogEvents", {
                "logGroupName": LOG_GROUP,
                "logStreamName": stream,
                "logEvents": [{"timestamp": int(time.time() * 1000), "message": marker}],
            }, creds)
        except AwsError as e:
            # The stream was deleted under a running shipper: make it again, once.
            if last or e.kind != "ResourceNotFoundException":
                raise
            STREAM = None
            continue
        if out.get("rejectedLogEventsInfo"):
            raise RuntimeError("PutLogEvents rejected the event")
        return stream


DELIVERING = False


def ship(marker):
    """True when CloudWatch Logs accepted the marker. Says so at the first success and at the first one after a failure: host/install.sh reads that line."""
    global DELIVERING
    for attempt in range(5):
        try:
            stream = ship_marker(marker)
        except Exception as exc:
            DELIVERING = False
            say(f"send attempt {attempt + 1} failed: {exc}")
            time.sleep(min(RETRY_SECONDS_MAX, 2 ** attempt))
        else:
            if not DELIVERING:
                DELIVERING = True
                say(f"CloudWatch Logs accepted \"{marker}\" in {LOG_GROUP} {stream}")
            return True
    return False


def save_cursor(cursor):
    if not cursor:
        return
    tmp = CURSOR_FILE + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write(cursor)
    os.replace(tmp, CURSOR_FILE)


def beat(proc):
    try:
        while proc.poll() is None:
            print(HEARTBEAT, flush=True)
            time.sleep(HEARTBEAT_SECONDS)
    except BaseException:
        # Without this thread the shipper would work and the alarm would say that it does not: end, and systemd starts a whole one.
        os._exit(1)


def main():
    # Two matches on one field: journalctl shows the lines of either unit. --no-tail: every line from the start point, not the last ten.
    cmd = ["journalctl", "-f", "--no-pager", "--no-tail", "-o", "json", f"_SYSTEMD_UNIT={API_UNIT}", f"_SYSTEMD_UNIT={OWN_UNIT}"]
    saved = ""
    if os.path.exists(CURSOR_FILE):
        saved = open(CURSOR_FILE, encoding="utf-8").read().strip()
    if saved:
        cmd.extend(["--after-cursor", saved])
    else:
        # From this second on, not from where journalctl happens to start: the first heartbeat must not be missed.
        cmd.append(f"--since=@{int(time.time())}")
    proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, text=True, encoding="utf-8", errors="replace", bufsize=1)
    assert proc.stdout is not None
    threading.Thread(target=beat, args=(proc,), daemon=True).start()
    last_saved = time.monotonic() - 30.0  # the cursor of the first line is saved
    seen = False
    for line in proc.stdout:
        line = line.strip()
        if not line:
            continue
        try:
            entry = json.loads(line)
        except json.JSONDecodeError:
            continue
        seen = True
        cursor = entry.get("__CURSOR", "")
        msg = entry.get("MESSAGE", "")
        unit = entry.get("_SYSTEMD_UNIT", "")
        marker = None
        if isinstance(msg, str) and unit == OWN_UNIT:
            # Only this unit can send a heartbeat: a line of the API that looks like one is not one.
            marker = HEARTBEAT if msg == HEARTBEAT else None
        elif isinstance(msg, str) and unit == API_UNIT:
            match = ALERT_RE.match(msg)
            marker = f"ALERT {match.group('marker')}" if match else None
        shipped = marker is not None and ship(marker)
        now_mono = time.monotonic()
        if shipped or now_mono - last_saved >= 30.0:
            save_cursor(cursor)
            last_saved = now_mono
    code = proc.wait()
    if saved and not seen and code > 0:
        # journalctl refused the saved cursor. Without this the unit would start into the same refusal for ever.
        say(f"journalctl ended with {code} before the first line; dropping the saved cursor")
        os.remove(CURSOR_FILE)
    sys.exit(code)


if __name__ == "__main__":
    main()
