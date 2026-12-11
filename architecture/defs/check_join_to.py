"""Cross-field rule schema f cannot express: (schema g: also join.through, which must be one of the list and needs join.to) when gaia:attrSpec.join.to is stated it must be one of the variable's gaia:attachesTo entries; with more than one entry it is required.
usage: python tools/check_join_to.py file.jsonld ...  (also importable: problems(doc) -> list of strings)"""
import json, sys


def problems(doc):
    out = []
    for v in doc.get('schema:variableMeasured', []):
        spec = v.get('gaia:attrSpec')
        if not spec: continue
        lst = v.get('gaia:attachesTo'); lst = [lst] if isinstance(lst, str) else (lst or [])
        to = spec.get('join', {}).get('to')
        if to is not None and to not in lst: out.append(f"{v.get('schema:name')}: join.to '{to}' is not one of gaia:attachesTo {lst}")
        th = spec.get('join', {}).get('through')
        if th is not None and th not in lst: out.append(f"{v.get('schema:name')}: join.through '{th}' is not one of gaia:attachesTo {lst}")
        if th is not None and to is None: out.append(f"{v.get('schema:name')}: join.through without join.to")
        if to is None and len(lst) > 1: out.append(f"{v.get('schema:name')}: {len(lst)} gaia:attachesTo entries and no join.to")
    return out


if __name__ == '__main__':
    for f in sys.argv[1:]:
        print(f, problems(json.load(open(f, encoding='utf-8'))) or 'ok')
