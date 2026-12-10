"""Tests for the draft recipe profile (schema/gaia_recipe_v0_1.yaml).

The example recipes in schema/recipes must validate, and each planted error must be caught.
The planted errors include the ones CDIF's own schema lets through (a misspelt gaia: key, a
bad value for a gaia: term).
"""
import copy
import json
from pathlib import Path

import pytest

jsonschema = pytest.importorskip('jsonschema')

ROOT = Path(__file__).resolve().parents[2]
SCHEMA = json.loads((ROOT / 'schema/generated/gaia_recipe_v0_1.schema.json').read_text())
RECIPES = sorted((ROOT / 'schema/recipes').glob('*.jsonld'))
PM25 = 'us_2014_2019_monthly_pm25_by_county_cdc'
VALIDATOR = jsonschema.Draft202012Validator(SCHEMA)


def load(name):
    return json.loads((ROOT / f'schema/recipes/{name}.jsonld').read_text())


def errors(doc):
    return [e.message for e in VALIDATOR.iter_errors(doc)]


@pytest.mark.parametrize('path', RECIPES, ids=[p.stem for p in RECIPES])
def test_example_recipes_are_valid(path):
    assert errors(json.loads(path.read_text())) == []


def test_there_are_examples_of_each_representation():
    kinds = {json.loads(p.read_text())['gaia:representation'] for p in RECIPES}
    assert kinds == {'vector', 'raster', 'table'}


def drop(*keys):
    def f(doc):
        node = doc
        for k in keys[:-1]:
            node = node[k]
        del node[keys[-1]]
    return f


def put(keys, value):
    def f(doc):
        node = doc
        for k in keys[:-1]:
            node = node[k]
        node[keys[-1]] = value
    return f


def rename(old, new):
    def f(doc):
        doc[new] = doc.pop(old)
    return f


# (name, recipe, change, text that must appear in an error)
PLANTED = [
    # schema i: gaia:joinsTo is gone, so the misspelling is of gaia:retrieval and of a key inside it
    ('misspelt gaia key', PM25, rename('gaia:retrieval', 'gaia:retreival'), 'gaia:retreival'),
    ('misspelt key inside a gaia object', PM25,
     lambda d: d['gaia:retrieval'].update({'gaia:urll': d['gaia:retrieval'].pop('gaia:url')}), 'gaia:urll'),
    ('retrieval method not in the list', PM25, put(['gaia:retrieval', 'gaia:method'], 'wget'), 'wget'),
    ('vector without a geometry type', 'mdc_hospitals', drop('gaia:geometryType'), 'gaia:geometryType'),
    ('gaia:joinsTo put back (removed in schema i)', PM25, put(['gaia:joinsTo'], {'gaia:table': 'us_2019_county_tl'}), 'gaia:joinsTo'),
    ('raster without a CRS', 'synthetic_raster_annual', drop('geosparql:crs'), 'geosparql:crs'),
    ('raster without files', 'synthetic_raster_annual', drop('gaia:files'), 'gaia:files'),
    ('validity written as one string', 'synthetic_raster_annual', put(['gaia:validity'], '2014/2019'), '2014/2019'),
    ('validity with a start only', 'synthetic_raster_annual',
     put(['gaia:validity'], {'gaia:start': '2014'}), 'is not valid under any of the given schemas'),
    ('neither retrieval nor derivation', 'mdc_hospitals', drop('gaia:retrieval'), 'is not valid under any of the given schemas'),
    ('both retrieval and derivation', 'mdc_2021_nlcd_land_cover',
     put(['gaia:retrieval'], {'gaia:method': 'manual'}), 'is valid under each of'),
    ('download without a URL', 'synthetic_raster_annual', drop('gaia:retrieval', 'gaia:url'), "'gaia:url' is a required property"),
    ('credential that is a value, not a name', PM25, put(['gaia:retrieval', 'gaia:credential'], 'my token 123'), 'my token 123'),
    ('Postgres type with the xsd prefix', 'mdc_hospitals',
     lambda d: d['schema:variableMeasured'][0].update({'cdif:physicalDataType': 'xsd:int4'}), 'xsd:int4'),
    ('min value as a string', 'mdc_hospitals',
     lambda d: d['schema:variableMeasured'][0].update({'schema:minValue': '1'}), "'1'"),
    ('concept id as a bare integer', 'synthetic_raster_annual',
     lambda d: d['schema:variableMeasured'][0].update({'schema:propertyID': [2052499839]}), '2052499839'),
    ('malformed checksum', 'synthetic_raster_annual',
     lambda d: d['gaia:files'][0].update({'spdx:checksum': 'TBD'}), 'TBD'),
    ('no declared profile', 'mdc_hospitals', drop('schema:subjectOf'), 'schema:subjectOf'),
    ('unknown derivation method', 'mdc_2021_nlcd_land_cover', put(['gaia:derivation', 'gaia:method'], 'blur'), 'blur'),
    ('empty version (schema i: the version is text, not a date, but not empty)', 'synthetic_raster_annual', put(['schema:version'], ''), "''"),
    ('CRS as a bare code', 'mdc_hospitals', put(['geosparql:crs'], {'@id': 'EPSG:4326'}), 'EPSG:4326'),
    # licence convention (schema/README.md): required, addresses only, the terms' words go in schema:conditionsOfAccess
    ('no licence', 'mdc_hospitals', drop('schema:license'), "'schema:license' is a required property"),
    ('licence written as text', 'mdc_hospitals', put(['schema:license'], ['CC BY 4.0']), 'CC BY 4.0'),
    # the profile marker: a recipe declares https://w3id.org/ohdsi/gaia/recipe/0.1 (what gaiaDB's loader reads)
    ('profile marker of another version', 'mdc_hospitals',
     lambda d: d['schema:subjectOf'].__setitem__('dcterms:conformsTo', [{'@id': 'https://w3id.org/ohdsi/gaia/recipe/0.2'}]),
     'does not contain items matching'),
    ('see-conditions without the conditions', 'mdc_hospitals',
     put(['schema:license'], ['https://w3id.org/ohdsi/gaia/license/see-conditions']), "'schema:conditionsOfAccess' is a required property"),
]


@pytest.mark.parametrize('name,recipe,change,expected', PLANTED, ids=[p[0] for p in PLANTED])
def test_planted_error_is_caught(name, recipe, change, expected):
    doc = copy.deepcopy(load(recipe))
    change(doc)
    found = errors(doc)
    assert found, f'{name}: nothing reported'
    assert any(expected in m for m in found), f'{name}: expected {expected!r} in {found}'


@pytest.mark.parametrize('what,recipe,change', [
    ('vector without a label column (schema i: optional)', 'mdc_hospitals', drop('gaia:labelColumn')),
    ('no validity (schema i: optional)', 'mdc_hospitals', drop('gaia:validity')),
    ('no update frequency (schema i: optional)', 'mdc_hospitals', drop('gaia:updateFrequency')),
    ('version as text (schema i)', 'synthetic_raster_annual', put(['schema:version'], 'v2024.1 (final)')),
    ('licence not stated by the publisher', 'mdc_hospitals', put(['schema:license'], ['https://w3id.org/ohdsi/gaia/license/not-stated'])),
    ('licence terms in words', 'mdc_hospitals', lambda d: d.update({
        'schema:license': ['https://w3id.org/ohdsi/gaia/license/see-conditions'],
        'schema:conditionsOfAccess': ['Free to use with attribution (publisher terms page, read 2026-12-11).']})),
], ids=lambda x: x if isinstance(x, str) else None)
def test_what_schema_i_relaxed_is_valid(what, recipe, change):
    doc = copy.deepcopy(load(recipe))
    change(doc)
    assert errors(doc) == [], what


# An explicit null is refused everywhere: JSON-LD drops a null value, so it says nothing that leaving the key out does not.
# Leave an optional key out instead. (The generator is run with include_null=False.)
@pytest.mark.parametrize('what,recipe,keys', [
    ('label column', 'mdc_hospitals', ['gaia:labelColumn']),
    ('description', 'mdc_hospitals', ['schema:description']),
    ('update frequency', 'mdc_hospitals', ['gaia:updateFrequency']),
    ('licence', 'mdc_hospitals', ['schema:license']),
    ('credential inside retrieval', PM25, ['gaia:retrieval', 'gaia:credential']),
    ('unit of a variable', 'mdc_hospitals', ['schema:variableMeasured', 0, 'schema:unitCode']),
], ids=lambda x: x if isinstance(x, str) else None)
def test_explicit_null_is_refused(what, recipe, keys):
    doc = copy.deepcopy(load(recipe))
    put(keys, None)(doc)
    assert errors(doc), f'{what}: null accepted'


def test_generated_schema_allows_no_null():
    text = json.dumps(SCHEMA)
    assert '"null"' not in text


def test_generated_schema_is_current():
    pytest.importorskip('linkml')
    import importlib.util
    spec = importlib.util.spec_from_file_location('build_recipe_schema', ROOT / 'architecture/defs/build_recipe_schema.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    assert (ROOT / 'schema/generated/gaia_recipe_v0_1.schema.json').read_text() == module.build()


# --- schema i: the planted errors and controls of schemas f, g and i (recipes-work, jobs F, M and W) --------------------------
# Bases are recipes of the working set in schema/recipes/schema-i-bases/. A negative case is caught when the recipe schema
# reports an error or one of the two cross-field checks next to the build script does (rules JSON Schema cannot state across
# fields: join.to and join.through against gaia:attachesTo; geometry_type_in against gaia:geometryType). Positive cases are
# valid under both. The two cases decided by tools/stamp_conformance.py (CDIF entries) are not schema tests and are not here.
import importlib.util


def _check_module(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / f'architecture/defs/{name}.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


check_join_to = _check_module('check_join_to')
check_cross_i = _check_module('check_cross_i')
L = lambda source, recipe: json.loads((ROOT / f'schema/recipes/schema-i-bases/{recipe}.jsonld').read_text(encoding='utf-8'))
base = L('us_2018_county_svi_cdc', 'us_2018_county_svi_cdc')
geo = L('us_2018_county_tl', 'us_2018_county_tl')
thr = L('us_cdc_state_system_tobacco', 'us_cdc_state_tobacco_tax_through')
mp = L('us_census_state_codes', 'us_census_state_codes')
pf = L('us_epa_nei', 'us_epa_nei')       # a table recipe built with point_from, EPSG:4326
v1 = lambda x: x['schema:variableMeasured'][1]['gaia:attrSpec']
VAR = lambda x: x['schema:variableMeasured'][1]
OLD = [("misspelt piece key (colum)", base, lambda x: v1(x)['select'].__setitem__('value_as_number', {"colum": "E_TOTPOP"})),
       ("two forms in one piece (column + constant)", base, lambda x: v1(x)['select'].__setitem__('value_as_number', {"column": "A", "constant": 1})),
       ("unknown destination column", base, lambda x: v1(x)['select'].__setitem__('value_as_text', {"column": "A"})),
       ("v0.2 form: join key inside select", base, lambda x: v1(x)['select'].__setitem__('geom_join_column', {"column": "FIPS"})),
       ("join missing", base, lambda x: v1(x).pop('join')),
       ("pad given as a string", base, lambda x: v1(x)['join']['key']['parts'][0].__setitem__('pad', "5")),
       ("filter with SQL-style operator", base, lambda x: v1(x).__setitem__('where', [{"column": "ST", "operator": "=", "value": "12"}])),
       ("filter with two operators", base, lambda x: v1(x).__setitem__('where', [{"column": "ST", "equals": "12", "starts_with": "1"}])),
       ("free-text SQL in a piece", base, lambda x: v1(x)['select'].__setitem__('value_as_number', {"sql": "CAST(a AS float)*2"})),
       ("gaia:transform script put back", base, lambda x: x['gaia:retrieval'].__setitem__('gaia:transform', {"gaia:engine": "sql", "gaia:reason": "r", "gaia:script": "select 1"})),
       ("attrSpec without attachesTo", base, lambda x: VAR(x).pop('gaia:attachesTo')),
       ("vector source without geomSpec", geo, lambda x: x.pop('gaia:geomSpec')),
       ("geomSpec without geom_source_coding", geo, lambda x: x['gaia:geomSpec']['select'].pop('geom_source_coding')),
       ("date format with an unknown token (DDMMMYYYY)", base, lambda x: x['schema:variableMeasured'][0].__setitem__('gaia:dateFormat', 'DDMMMYYYY')),
       ("date format in strptime style (%d%b%Y)", base, lambda x: x['schema:variableMeasured'][0].__setitem__('gaia:dateFormat', '%d%b%Y')),
       ("date format lower case (ddmonyyyy)", base, lambda x: v1(x)['select'].__setitem__('attr_start_date', {"column": "D", "date_format": "ddmonyyyy"})),
       ("first_present with one column", geo, lambda x: x['gaia:geomSpec']['select'].__setitem__('geom_name', {"first_present": ["NAME"]}))]
NEW = [("NEW join.to not in the attachesTo list", base, lambda x: (VAR(x).__setitem__('gaia:attachesTo', ['us_2018_county_tl']), v1(x)['join'].__setitem__('to', 'us_2019_county_tl'))),
       ("NEW two attachesTo entries and no join.to", base, lambda x: VAR(x).__setitem__('gaia:attachesTo', ['us_2018_county_tl', 'us_2019_county_tl'])),
       ("NEW sha256 of the wrong length (63 characters)", base, lambda x: x['gaia:files'][0].__setitem__('gaia:sha256', 'a' * 63)),
       ("NEW sha256 in upper case", base, lambda x: x['gaia:files'][0].__setitem__('gaia:sha256', 'A' * 64)),
       ("NEW empty gaia:missing", base, lambda x: VAR(x).__setitem__('gaia:missing', [])),
       ("NEW gaia:missing as a bare string", base, lambda x: VAR(x).__setitem__('gaia:missing', '-9')),
       ("NEW cdi:nullSequence written by an author", base, lambda x: VAR(x).__setitem__('cdi:nullSequence', '-9')),
       ("NEW gaia:joinsTo present", base, lambda x: x.__setitem__('gaia:joinsTo', {'gaia:table': 'us_2018_county_tl'})),
       ("NEW attachesTo as a bare string (the old form)", base, lambda x: VAR(x).__setitem__('gaia:attachesTo', 'us_2018_county_tl')),
       ("NEW attachesTo as an empty list", base, lambda x: VAR(x).__setitem__('gaia:attachesTo', [])),
       ("NEW placeKey without a system", geo, lambda x: x.__setitem__('gaia:placeKey', {'vintage': '2018'})),
       ("NEW placeKey as plain text", geo, lambda x: x.__setitem__('gaia:placeKey', 'GEOID/FIPS 2018')),
       ("NEW placeKey with a third field", geo, lambda x: x.__setitem__('gaia:placeKey', {'system': 'GEOID/FIPS', 'level': 'county'})),
       ("NEW join.placeKey without a system", base, lambda x: v1(x)['join'].__setitem__('placeKey', {'vintage': '2018'})),
       ("NEW priorVersionsAvailable as text", base, lambda x: x['gaia:retrieval'].__setitem__('gaia:priorVersionsAvailable', 'yes')),
       ("NEW publisher without a name", base, lambda x: x.__setitem__('schema:publisher', {'schema:url': 'x'})),
       ("NEW geometry type not in the list (polyline)", geo, lambda x: x.__setitem__('gaia:geometryType', 'polyline')),
       ("NEW date_format on a key piece, bad token", base, lambda x: v1(x)['select'].__setitem__('attr_start_date', {'key': {'parts': [{'column': 'Y'}]}, 'date_format': 'yyyy'}))]
POS = [("POSITIVE control: unchanged base recipe", base, lambda x: None), ("POSITIVE control: unchanged geometry recipe", geo, lambda x: None),
       ("POSITIVE geometry type polygon", geo, lambda x: x.__setitem__('gaia:geometryType', 'polygon')), ("POSITIVE geometry type linestring", geo, lambda x: x.__setitem__('gaia:geometryType', 'linestring')),
       ("POSITIVE schema:version as text (v2024.1 (final))", geo, lambda x: x.__setitem__('schema:version', 'v2024.1 (final)')),
       ("POSITIVE no labelColumn on a vector recipe", geo, lambda x: x.pop('gaia:labelColumn', None)),
       ("POSITIVE publisher and boundaryLevel", geo, lambda x: (x.__setitem__('schema:publisher', {'schema:name': 'US Census Bureau'}), x.__setitem__('gaia:boundaryLevel', 'county'))),
       ("POSITIVE two attachesTo entries with join.to", base, lambda x: (VAR(x).__setitem__('gaia:attachesTo', ['us_2018_county_tl', 'us_2019_county_tl']), v1(x)['join'].__setitem__('to', 'us_2019_county_tl'))),
       ("POSITIVE gaia:missing with two codes", base, lambda x: VAR(x).__setitem__('gaia:missing', ['-9', 'NA'])),
       ("POSITIVE date_format on a key piece", base, lambda x: v1(x)['select'].__setitem__('attr_start_date', {'key': {'parts': [{'column': 'Y'}, {'column': 'M'}]}, 'date_format': 'YYYYMM'})),
       ("POSITIVE priorVersionsAvailable true", base, lambda x: x['gaia:retrieval'].__setitem__('gaia:priorVersionsAvailable', True))]
POS = [(n, bb, (lambda x: (x.__setitem__('schema:publisher', {'@type': ['schema:Organization'], 'schema:name': 'US Census Bureau'}), x.__setitem__('gaia:boundaryLevel', 'county'))) if n == 'POSITIVE publisher and boundaryLevel' else m) for n, bb, m in POS]

tv = lambda x: x['schema:variableMeasured'][1]
tj = lambda x: x['schema:variableMeasured'][1]['gaia:attrSpec']['join']
G = [("G through without to", thr, lambda x: tj(x).pop('to')),
     ("G through not in gaia:attachesTo", thr, lambda x: tv(x).__setitem__('gaia:attachesTo', ['us_2023_state_tl'])),
     ("G through as a list", thr, lambda x: tj(x).__setitem__('through', ['us_census_state_codes'])),
     ("G through with an invalid source id (upper case)", thr, lambda x: tj(x).__setitem__('through', 'US_Census')),
     ("G mapping recipe with a geometry load (gaia:geomSpec)", mp, lambda x: x.__setitem__('gaia:geomSpec', {'select': {}})),
     ("G mapping recipe with geometryType", mp, lambda x: x.__setitem__('gaia:geometryType', 'point')),
     ("G mapping recipe without gaia:mapSpec", mp, lambda x: x.pop('gaia:mapSpec')),
     ("G mapping recipe with an attribute load on a variable", mp, lambda x: x['schema:variableMeasured'][0].update({'gaia:attachesTo': ['us_2023_state_tl'], 'gaia:attrSpec': tv(thr)['gaia:attrSpec']})),
     ("G mapSpec without a to side", mp, lambda x: x['gaia:mapSpec'].pop('to')),
     ("G mapSpec side without a system", mp, lambda x: x['gaia:mapSpec']['from'].pop('system')),
     ("G mapSpec value as a constant (not a column or key piece)", mp, lambda x: x['gaia:mapSpec']['to'].__setitem__('value', {'constant': '01'})),
     ("G mapSpec with an extra field", mp, lambda x: x['gaia:mapSpec'].__setitem__('default', 'x')),
     ("G gaia:mapSpec on a table recipe", base, lambda x: x.__setitem__('gaia:mapSpec', mp['gaia:mapSpec'])),
     ("G representation not in the list (lookup)", mp, lambda x: x.__setitem__('gaia:representation', 'lookup')),
     ("G conditionsOfAccess as a bare string", geo, lambda x: x.__setitem__('schema:conditionsOfAccess', 'free use')),
     ("G conditionsOfAccess as an empty list", geo, lambda x: x.__setitem__('schema:conditionsOfAccess', [])),
     ("G conditionsOfAccess list holding a number", geo, lambda x: x.__setitem__('schema:conditionsOfAccess', [1]))]
GPOS = [("POSITIVE g: the mapping recipe as it is", mp, lambda x: None), ("POSITIVE g: the through recipe as it is", thr, lambda x: None),
        ("POSITIVE g: conditionsOfAccess as a one-entry list", geo, lambda x: x.__setitem__('schema:conditionsOfAccess', ['free use with attribution'])),
        ("POSITIVE g: a mapping recipe with a qualifier", mp, lambda x: x['gaia:mapSpec'].__setitem__('qualifier', {'column': 'STATE_NAME'})),
        ("POSITIVE g: a mapping side keyed on a key piece with a vintage", mp, lambda x: x['gaia:mapSpec']['to'].update({'vintage': '2020', 'value': {'key': {'parts': [{'column': 'STATE'}]}}})),
        ("POSITIVE g: a recipe with no CDIF entries in conformsTo", geo, lambda x: x['schema:subjectOf'].__setitem__('dcterms:conformsTo', [{'@id': 'https://w3id.org/ohdsi/gaia/recipe/0.1'}]))]

pf = L('us_epa_nei', 'us_epa_nei')       # a table recipe built with point_from, EPSG:4326, label column with a space
gtype = lambda x, vals: x['gaia:geomSpec'].__setitem__('where', x['gaia:geomSpec'].get('where', []) + [{'geometry_type_in': vals}])
def _assumed_nocrs(x): x['gaia:crsAssumed'] = True; x.pop('geosparql:crs')
def _two_terms(x): x['gaia:geomSpec']['where'] = [{'geometry_type_in': ['polygon']}, {'geometry_type_in': ['multipolygon']}]
I = [("I crsAssumed true with a CRS that is not 4326 (4269)", pf, lambda x: (x.__setitem__('gaia:crsAssumed', True), x.__setitem__('geosparql:crs', {'@id': 'http://www.opengis.net/def/crs/EPSG/0/4269'}))),
     ("I crsAssumed true with no point_from (geometry from the file, CRS 4326)", geo, lambda x: (x.__setitem__('gaia:crsAssumed', True), x.__setitem__('geosparql:crs', {'@id': 'http://www.opengis.net/def/crs/EPSG/0/4326'}))),
     ("I crsAssumed true with no geosparql:crs", pf, _assumed_nocrs),
     ("I crsAssumed as the text yes", pf, lambda x: x.__setitem__('gaia:crsAssumed', 'yes')),
     ("I geometry_type_in in an attribute where", base, lambda x: v1(x).__setitem__('where', [{'geometry_type_in': ['point']}])),
     ("I geometry_type_in with an unknown type (polyline)", geo, lambda x: gtype(x, ['polyline'])),
     ("I geometry_type_in with an unknown type (mixed)", geo, lambda x: gtype(x, ['mixed'])),
     ("I geometry_type_in with an upper-case type (Polygon)", geo, lambda x: gtype(x, ['Polygon'])),
     ("I geometry_type_in as an empty list", geo, lambda x: gtype(x, [])),
     ("I geometry_type_in as a bare string", geo, lambda x: gtype(x, 'polygon')),
     ("I geometry_type_in with a repeated value", geo, lambda x: gtype(x, ['polygon', 'polygon'])),
     ("I geometry_type_in together with a column in one term", geo, lambda x: x['gaia:geomSpec'].__setitem__('where', [{'column': 'A', 'geometry_type_in': ['polygon']}])),
     ("I two geometry_type_in terms in one where", geo, _two_terms),
     ("I gaia:geometryType not in the listed types (list point, geometryType multipolygon)", geo, lambda x: gtype(x, ['point'])),
     ("I polygon and multipolygon listed, gaia:geometryType polygon (the single form)", geo, lambda x: (gtype(x, ['polygon', 'multipolygon']), x.__setitem__('gaia:geometryType', 'polygon')))]
IPOS = [("POSITIVE i: crsAssumed true on a point_from recipe in EPSG:4326", pf, lambda x: x.__setitem__('gaia:crsAssumed', True)),
        ("POSITIVE i: crsAssumed false on a recipe with a file-declared CRS", geo, lambda x: x.__setitem__('gaia:crsAssumed', False)),
        ("POSITIVE i: geometry_type_in [point] on a point recipe", pf, lambda x: gtype(x, ['point'])),
        ("POSITIVE i: geometry_type_in [polygon, multipolygon] with gaia:geometryType multipolygon", geo, lambda x: gtype(x, ['polygon', 'multipolygon'])),
        ("POSITIVE i: geometry_type_in [polygon] with gaia:geometryType polygon", geo, lambda x: (gtype(x, ['polygon']), x.__setitem__('gaia:geometryType', 'polygon'))),
        ("POSITIVE i: geometry_type_in next to another filter", geo, lambda x: x['gaia:geomSpec'].__setitem__('where', [{'column': 'STATEFP', 'equals': '12'}, {'geometry_type_in': ['multipolygon']}])),
        ("POSITIVE i: a label column with a space", pf, lambda x: x.__setitem__('gaia:labelColumn', 'site name')),
        ("POSITIVE i: a label column without a space", pf, lambda x: x.__setitem__('gaia:labelColumn', 'site_name'))]


def _cross_field(doc):
    return check_join_to.problems(doc) + check_cross_i.problems(doc)


SCHEMA_I_NEGATIVE = [(n, b, m) for n, b, m in OLD + NEW + G + I]
SCHEMA_I_POSITIVE = [(n, b, m) for n, b, m in POS + GPOS + IPOS]


@pytest.mark.parametrize('name,recipe,change', SCHEMA_I_NEGATIVE, ids=[c[0] for c in SCHEMA_I_NEGATIVE])
def test_schema_i_planted_error_is_caught(name, recipe, change):
    doc = copy.deepcopy(recipe)
    change(doc)
    assert errors(doc) or _cross_field(doc), f'{name}: neither the schema nor the cross-field checks report anything'


@pytest.mark.parametrize('name,recipe,change', SCHEMA_I_POSITIVE, ids=[c[0] for c in SCHEMA_I_POSITIVE])
def test_schema_i_control_is_valid(name, recipe, change):
    doc = copy.deepcopy(recipe)
    change(doc)
    assert errors(doc) == []
    assert _cross_field(doc) == []


def test_schema_i_has_the_expected_number_of_cases():
    # 17 earlier controls, 18 from schema f, 17 from schema g (the 18th, 68 in all, is decided by stamp_conformance), 15 from schema i;
    # 25 valid controls (the 26th is the stamp one)
    assert (len(OLD), len(NEW), len(G), len(I)) == (17, 18, 17, 15)
    assert len(SCHEMA_I_POSITIVE) == 25


@pytest.mark.parametrize('name', ['us_2018_county_svi_cdc', 'us_2018_county_tl', 'us_cdc_state_tobacco_tax_through', 'us_census_state_codes', 'us_epa_nei'])
def test_schema_i_base_recipes_are_valid(name):
    doc = L(None, name)
    assert errors(doc) == []
    assert _cross_field(doc) == []
