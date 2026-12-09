> **Moved.** This guard is now `attest` in [appsec-gates](https://github.com/Unskilled0ne/appsec-gates), alongside the other application-security guards and an AST scanner. This repository is archived.

# attest

**An HTTPS client that verifies the server certificate — `verify=False` proven dangerous both ways in CI.**

TLS protects a connection only if the client checks the server's certificate
against a trust anchor. `verify=False` — the usual "fix" for a certificate error
— makes the client accept *any* certificate, including an attacker's, so a
machine-in-the-middle reads and rewrites the "encrypted" traffic. `attest` stands
up a self-signed HTTPS server and shows the unverified client **accepting its
untrusted cert**, then shows the verifying client rejecting it — on every push.

```
get_unverified(url)                 ─► 200, reads "secret-data" over an untrusted cert  → MITM-OPEN (the risk)
get_verified(url)                    ─► SSLError (cert not trusted)                       → REJECTED
get_verified(url, verify=<pinned CA>)─► 200, over the server's real cert                  → OK (trusted)
```

## How it works

[`attest.py`](attest.py):

- **`get_verified(url, verify=True)`** — leaves certificate verification on.
  Against a server whose cert does not chain to a trusted CA it raises
  `requests.exceptions.SSLError`. For a private service, pass a CA bundle path to
  `verify=` to pin your own CA — verification then succeeds for that cert only.
- **`get_unverified(url)`** — `verify=False`, included only to demonstrate that
  an untrusted certificate is accepted in the tests.

The test generates a self-signed certificate and runs the HTTPS server and the
client together inside the container on `127.0.0.1` (no published ports).

## Run it

Requires Docker.

```bash
bash tests/run_tls.sh
```

Expected tail:

```
 attest tls verification: 3 passed, 0 failed
```

## Layout

```
attest.py            get_verified (verification on / pinned CA) + get_unverified (the demo)
tests/test_attest.py the two-way proof (verify=False accepts a self-signed cert; verify=True rejects; pinned CA accepts)
tests/run_tls.sh     runs it in a pinned Python image
.github/workflows/   CI: the TLS-verification proof + shellcheck
```

## Limits (what this does and does not prove)

- **Never ship `verify=False`.** If a cert error is blocking you, fix trust: add
  the CA to the trust store, or pin it with `verify=<ca.pem>`. Disabling
  verification turns TLS into obfuscation.
- **Verification includes the hostname.** `requests`/`urllib3` check the name as
  well as the chain; if you drop to a raw `ssl` context, set
  `check_hostname=True` and `CERT_REQUIRED` yourself — a valid cert for the wrong
  host is still an attacker's cert.
- **Pinning has an operational cost.** A pinned CA/cert must be rotated before it
  expires or you cause an outage; pin the CA (longer-lived) rather than a leaf
  where you can, and plan rotation.
- **`get_unverified` is a teaching device** that must never ship.

## License

MIT — see [LICENSE](LICENSE).
