# Tool: Claude Code (Claude Opus 5.5)
# Language stack: Python 3 (ZAP --hook for zap-api-scan.py)
# Prompt Summary: "PA4 ZAP import check: record which URLs ZAP requested from openapi.json and the status each got (no active scan)"
# AI Contribution: Whole file: ZAP --hook that reads ZAP's own message history before shutdown and writes it to /zap/wrk (~100%)
# Human Modifications: None yet
# Verification: Run once as zap-api-scan.py --hook against the naive build; output checked against ZAP's own import count
# Confidence: High
#
# Read-only: it only queries ZAP's API (core.messages) for requests ZAP already sent; it sends nothing to the target.

import json


def zap_pre_shutdown(zap):
    out = []
    for m in zap.core.messages():
        req_header = m.get('requestHeader', '')
        first_line = req_header.split('\r\n', 1)[0]
        resp_header = m.get('responseHeader', '')
        status_line = resp_header.split('\r\n', 1)[0]
        out.append({
            'id': m.get('id'),
            'requestLine': first_line,
            'requestHeader': req_header,
            'requestBody': m.get('requestBody', ''),
            'responseStatusLine': status_line,
            'responseBody': m.get('responseBody', '')[:500],
        })
    with open('/zap/wrk/zap-messages.json', 'w') as f:
        json.dump(out, f, indent=2)
    with open('/zap/wrk/zap-requested-urls.txt', 'w') as f:
        for o in out:
            f.write('{0}\t{1}\n'.format(o['requestLine'], o['responseStatusLine']))
