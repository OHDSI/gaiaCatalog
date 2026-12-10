"""Cross-field rules of schema i (job W) that are clearer as checks than as JSON Schema (crsAssumed is also an allOf in the schema, so the recipe schema catches it too).
  gaia:crsAssumed true: geosparql:crs must be EPSG:4326 and the geometry must be built with point_from.
  geometry_type_in: only in gaia:geomSpec.where (never in an attribute where), at most one term, and gaia:geometryType must be one of the listed values
  (when both the single and the multi form are listed, gaia:geometryType is the multi form).
usage: python tools/check_cross_i.py file.jsonld ...  (also importable: problems(doc) -> list of strings)"""
import json, sys
EPSG4326 = 'http://www.opengis.net/def/crs/EPSG/0/4326'
MULTI = {'point': 'multipoint', 'linestring': 'multilinestring', 'polygon': 'multipolygon'}


def problems(doc):
    out = []
    if doc.get('gaia:crsAssumed') is True:
        c = doc.get('geosparql:crs'); cid = c.get('@id') if isinstance(c, dict) else None
        if cid != EPSG4326: out.append(f'gaia:crsAssumed is true but geosparql:crs is {cid!r}, not EPSG:4326')
        gl = ((doc.get('gaia:geomSpec') or {}).get('select') or {}).get('geom_local_value')
        if not (isinstance(gl, dict) and 'point_from' in gl): out.append('gaia:crsAssumed is true but the geometry is not built with point_from')
    gw = (doc.get('gaia:geomSpec') or {}).get('where') or []
    terms = [f for f in gw if isinstance(f, dict) and 'geometry_type_in' in f]
    if len(terms) > 1: out.append(f'{len(terms)} geometry_type_in terms in gaia:geomSpec.where (at most one)')
    for t in terms:
        vals = t['geometry_type_in']
        if not isinstance(vals, list): continue
        gt = doc.get('gaia:geometryType')
        if gt is not None and gt not in vals: out.append(f'gaia:geometryType {gt!r} is not in geometry_type_in {vals}')
        for single, multi in MULTI.items():
            if single in vals and multi in vals and gt is not None and gt != multi: out.append(f'geometry_type_in lists {single} and {multi}: gaia:geometryType must be {multi}, not {gt!r}')
    for i, v in enumerate(doc.get('schema:variableMeasured') or []):
        for f in ((v.get('gaia:attrSpec') or {}).get('where') or []):
            if isinstance(f, dict) and 'geometry_type_in' in f: out.append(f'{v.get("schema:name")}: geometry_type_in in an attribute where (geometry where only)')
    return out


if __name__ == '__main__':
    for f in sys.argv[1:]:
        print(f, problems(json.load(open(f, encoding='utf-8'))) or 'ok')
