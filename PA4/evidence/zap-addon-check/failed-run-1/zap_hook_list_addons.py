# Tool: Claude Code (Claude Opus 5.5)
# Language stack: Python 3 (ZAP --hook for zap-api-scan.py)
# Prompt Summary: "PA4 ZAP add-on check: confirm add-on updates are off with -z -silent and record the add-on versions the scan ran with"
# AI Contribution: Whole file: hook that lists ZAP's installed add-ons (id, version, status) after start-up and writes them to /zap/wrk (~100%)
# Human Modifications: None yet
# Verification: Run once as zap-api-scan.py -S --hook against the naive build; output compared with the add-on files shipped in the image
# Confidence: High
#
# Read-only: it only queries ZAP's own API (core.version, autoupdate.installed_add_ons); it sends nothing to the target.

import json


def zap_started(zap, target):
    addons = zap.autoupdate.installed_add_ons
    rows = sorted(
        ({'id': a.get('id'), 'name': a.get('name'), 'version': a.get('version'),
          'status': a.get('status'), 'file': a.get('file')} for a in addons),
        key=lambda r: r['id'] or '')
    with open('/zap/wrk/zap-addons.json', 'w') as f:
        json.dump({'zapVersion': zap.core.version, 'addons': rows}, f, indent=2)
    with open('/zap/wrk/zap-addons.txt', 'w') as f:
        f.write('ZAP {0}\n'.format(zap.core.version))
        for r in rows:
            f.write('{0}\t{1}\t{2}\t{3}\n'.format(r['id'], r['version'], r['status'], r['file']))
