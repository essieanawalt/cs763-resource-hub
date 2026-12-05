#!/usr/bin/env python3
# Tool: Claude Code (Claude Opus 5.5)
# Language stack: Python 3 (standard library only)
# Prompt Summary: "PA4 scan prep: write a per-scan copy of openapi.json for one build and one ticket id, each operation with its own full path parameter and a single example"
# AI Contribution: Whole file: argument handling, path-level $ref removal and per-operation full path parameters, x-scan-copy record, output path (~100%)
# Human Modifications: None yet
# Verification: Run for the naive build with a ticket id from create-ticket.sh; copy validated with openapi-spec-validator 0.7.2 (OK); compared with openapi.json (only the 4 path-level refs, 8 per-operation parameters and x-scan-copy differ); openapi.json checksum unchanged; ZAP 2.17.1 safe-mode run (-S -z -silent, naive build) requested every per-operation id (PA4/evidence/zap-addon-check/run-2-per-operation-params/zap-requested-urls.txt); not run for the secure build
# Confidence: High
#
# Usage: make-scan-openapi.py naive|secure <ticketId>
# Reads ../openapi.json (never writes it) and writes ../inputs/openapi-<build>.json.
#
# ZAP uses only the first example of a parameter. In openapi.json the assetId and
# ticketId path parameters are shared: each of the four {assetId}/{ticketId} paths has
# a path-level "parameters": [{"$ref": "#/components/parameters/..."}]. ZAP 2.17.1 did
# not honour operation-level overrides of those (PA4/evidence/zap-addon-check run 1).
# So in the copy only: the path-level $ref is removed from those four paths, and every
# operation on them gets its own full parameter (the shared definition, inlined, with
# "examples" cut to the one value for that operation). components.parameters is kept
# as it is. Nothing else in the document is changed.

import copy
import datetime
import json
import os
import sys
import uuid

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, '..', 'openapi.json')
OUT_DIR = os.path.join(HERE, '..', 'inputs')

ASSET_LICENSE = '50000000-0000-4000-8000-000000000003'
ASSET_LAPTOP = '50000000-0000-4000-8000-000000000002'
ASSET_VOUCHER = '50000000-0000-4000-8000-000000000004'

# path -> shared parameter name
SHARED_PATHS = {
    '/api/v1/assets/{assetId}': 'assetId',
    '/api/v1/assets/{assetId}/return': 'assetId',
    '/api/v1/assets/tickets/{ticketId}': 'ticketId',
    '/api/v1/assets/tickets/{ticketId}/allocate': 'ticketId',
}

# (path, method) -> asset example key in components.parameters.assetId.examples
ASSET_OPS = {
    ('/api/v1/assets/{assetId}', 'get'): 'license',
    ('/api/v1/assets/{assetId}', 'put'): 'license',
    ('/api/v1/assets/{assetId}', 'delete'): 'voucher',
    ('/api/v1/assets/{assetId}/return', 'post'): 'physicalLaptop',
}
EXPECTED_ASSET_VALUES = {'license': ASSET_LICENSE, 'physicalLaptop': ASSET_LAPTOP, 'voucher': ASSET_VOUCHER}

HTTP_METHODS = ('get', 'put', 'post', 'delete', 'options', 'head', 'patch', 'trace')
BUILDS = ('naive', 'secure')


def fail(msg):
    print('error: ' + msg, file=sys.stderr)
    sys.exit(1)


def full_param(shared, example_key, summary, value):
    p = copy.deepcopy(shared)
    p.pop('example', None)
    p['examples'] = {example_key: {'summary': summary, 'value': value}}
    return p


def main():
    if len(sys.argv) != 3 or sys.argv[1] not in BUILDS:
        print('usage: make-scan-openapi.py naive|secure <ticketId>', file=sys.stderr)
        sys.exit(2)
    build, ticket_id = sys.argv[1], sys.argv[2]
    try:
        ticket_id = str(uuid.UUID(ticket_id))
    except ValueError:
        fail('ticket id is not a GUID: ' + ticket_id)

    with open(SRC, encoding='utf-8') as f:
        doc = json.load(f)
    out = copy.deepcopy(doc)
    shared = out['components']['parameters']

    changed = []
    for path, name in SHARED_PATHS.items():
        item = out['paths'][path]
        expected = [{'$ref': '#/components/parameters/' + name}]
        if item.get('parameters') != expected:
            fail('%s: path-level parameters are %r, expected %r' % (path, item.get('parameters'), expected))
        del item['parameters']

        for method in HTTP_METHODS:
            if method not in item:
                continue
            op = item[method]
            if any(p.get('name') == name for p in op.get('parameters', []) if isinstance(p, dict)):
                fail('%s %s already has its own %s parameter' % (method.upper(), path, name))
            if name == 'assetId':
                key = ASSET_OPS.get((path, method))
                if key is None:
                    fail('no asset chosen for %s %s' % (method.upper(), path))
                ex = shared['assetId']['examples'][key]
                if ex['value'] != EXPECTED_ASSET_VALUES[key]:
                    fail('assetId example %s is %s, expected %s' % (key, ex['value'], EXPECTED_ASSET_VALUES[key]))
                param = full_param(shared['assetId'], key, ex['summary'], ex['value'])
                value = ex['value']
            else:
                param = full_param(shared['ticketId'], 'scanTicket',
                                   'Ticket created for this scan by prep/create-ticket.sh', ticket_id)
                value = ticket_id
            op['parameters'] = [param] + op.get('parameters', [])
            changed.append('%s %s %s=%s' % (method.upper(), path, name, value))

    today = datetime.date.today().isoformat()
    out['info']['x-scan-copy'] = (
        'Generated per-scan copy of PA4/dast-scan-results/openapi.json by prep/make-scan-openapi.py, '
        'not the source description. Build: %s. Ticket id: %s. Date: %s. Only change: on the four '
        '{assetId}/{ticketId} paths the path-level $ref parameter is removed and each operation has its own '
        'full path parameter with one example (GET/PUT /api/v1/assets/{assetId} = %s license, '
        'DELETE /api/v1/assets/{assetId} = %s voucher, POST /api/v1/assets/{assetId}/return = %s laptop, '
        'every {ticketId} = the ticket id above).'
        % (build, ticket_id, today, ASSET_LICENSE, ASSET_VOUCHER, ASSET_LAPTOP)
    )

    os.makedirs(OUT_DIR, exist_ok=True)
    out_path = os.path.normpath(os.path.join(OUT_DIR, 'openapi-%s.json' % build))
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump(out, f, indent=2, ensure_ascii=False)
        f.write('\n')

    print('wrote %s (build=%s ticketId=%s)' % (out_path, build, ticket_id))
    for c in changed:
        print('  ' + c)


if __name__ == '__main__':
    main()
