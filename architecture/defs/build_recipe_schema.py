"""Generate schema/generated/gaia_recipe_v0_1.schema.json from schema/gaia_recipe_v0_1.yaml.

LinkML's JSON Schema generator writes the JSON key of a slot (its alias, for example
"gaia:representation") for properties, but the slot NAME ("representation") inside the
if/then blocks of class rules. With prefixed keys the rules would never fire. This script
generates the schema and rewrites the rule properties to the aliases, so the YAML stays
the one source. It also writes class-level exactly_one_of and any_of, which the generator
leaves out.

Usage: python architecture/defs/build_recipe_schema.py [--check]
(needs linkml, see schema/requirements.txt). --check fails if the generated file is stale.
"""
import json
import sys
from pathlib import Path

SCHEMA_DIR = Path(__file__).resolve().parents[2] / 'schema'
SOURCE = SCHEMA_DIR / 'gaia_recipe_v0_1.yaml'
TARGET = SCHEMA_DIR / 'generated' / 'gaia_recipe_v0_1.schema.json'


def rename(node, names) -> None:
    """Rewrite slot names to JSON keys inside the conditional blocks of a class."""
    if isinstance(node, dict):
        for key in ('allOf', 'anyOf', 'oneOf'):
            for rule in node.get(key, []) if isinstance(node.get(key), list) else []:
                fix(rule, names)
        # a class with exactly one rule gets its if/then/else directly on the class, not in an allOf
        for key in ('if', 'then', 'else'):
            if key in node:
                fix(node[key], names)
    return None


def fix(node, names) -> None:
    """Recursively spell properties and required lists with JSON keys."""
    if isinstance(node, dict):
        if isinstance(node.get('properties'), dict):
            node['properties'] = {names.get(k, k): v for k, v in node['properties'].items()}
        if isinstance(node.get('required'), list):
            node['required'] = [names.get(k, k) for k in node['required']]
        for value in node.values():
            fix(value, names)
    elif isinstance(node, list):
        for item in node:
            fix(item, names)


def build() -> str:
    """Return the JSON Schema text with rule properties spelled as JSON keys."""
    from linkml.generators.jsonschemagen import JsonSchemaGenerator
    from linkml_runtime.utils.schemaview import SchemaView

    schema = json.loads(JsonSchemaGenerator(str(SOURCE), include_null=False).serialize())
    view = SchemaView(str(SOURCE))
    # the generator inlines the tree_root class at the top of the document, open to extra keys
    root = next(n for n, c in view.all_classes().items() if c.tree_root)
    schema['additionalProperties'] = False
    nodes = list(schema.get('$defs', {}).items()) + [(root, schema)]
    for cls_name, cls in nodes:
        names = {s.name: (s.alias or s.name) for s in view.class_induced_slots(cls_name)} \
            if cls_name in view.all_classes() else {}
        rename(cls, names)
        cls_def = view.get_class(cls_name) if cls_name in view.all_classes() else None
        # class-level exactly_one_of / any_of of required slots (not written by the generator)
        for field, keyword in (('exactly_one_of', 'oneOf'), ('any_of', 'anyOf')):
            alts = getattr(cls_def, field, None) or []
            required = [[names.get(n, n) for n, c in (a.slot_conditions or {}).items() if c.required]
                        for a in alts]
            if required and all(required):
                cls[keyword] = [{'required': r} for r in required]
    add_what_the_generator_leaves_out(schema, view, root)
    # include_null=False covers the slots; the open class Any still lists "null" among its types, so take it out:
    # no value in a recipe may be an explicit null (leave the key out instead)
    any_def = schema.get('$defs', {}).get('Any')
    if any_def and isinstance(any_def.get('type'), list):
        any_def['type'] = [t for t in any_def['type'] if t != 'null']
    return json.dumps(schema, indent=2) + '\n'


def annotation(element, tag):
    """The annotation `tag` of a class or slot (SchemaView returns a dict or a JsonObj), or None."""
    found = element.annotations
    return found.get(tag) if isinstance(found, dict) else getattr(found, tag, None)


def add_what_the_generator_leaves_out(schema, view, root) -> None:
    """Add the JSON Schema that LinkML's generator does not write, from the YAML source.

    The YAML carries three things the generator (linkml 1.9.6) ignores or cannot write, and this step adds them:
      slot  list_elements_unique: true     -> "uniqueItems": true on the property
      slot  annotations.json_schema        -> replaces the property with this JSON Schema (an object keyed by value, a constant true)
      class annotations.json_schema_rules  -> JSON Schema rules appended to the class's allOf: conditions on a NESTED value
                                              (inside crs, geomSpec, attrSpec, variableMeasured items), which a LinkML rule cannot state
    Replacements and rules are written with the JSON keys (the aliases), as the generated schema spells them.
    """
    for cls_name in view.all_classes():
        cls = view.get_class(cls_name)
        targets = [schema['$defs'][cls_name]] if cls_name in schema.get('$defs', {}) else []
        if cls_name == root:
            targets.append(schema)
        slots = view.class_induced_slots(cls_name)
        for target in targets:
            for slot in slots:
                key = slot.alias or slot.name
                if key not in target.get('properties', {}):
                    continue
                if slot.list_elements_unique:
                    target['properties'][key]['uniqueItems'] = True
                note = annotation(slot, 'json_schema')
                if note is not None:
                    replacement = json.loads(note.value)
                    description = target['properties'][key].get('description')
                    if description and 'description' not in replacement:
                        replacement['description'] = description
                    target['properties'][key] = replacement
            rules = annotation(cls, 'json_schema_rules')
            if rules is not None:
                if 'allOf' not in target:
                    # a class with one LinkML rule keeps it directly on the class: move it into the allOf
                    target['allOf'] = [{k: target.pop(k) for k in ('if', 'then', 'else') if k in target}]
                    if not target['allOf'][0]:
                        target['allOf'] = []
                target['allOf'].extend(json.loads(rules.value))


if __name__ == '__main__':
    text = build()
    if '--check' in sys.argv:
        if not TARGET.exists() or TARGET.read_text() != text:
            sys.exit(f'{TARGET} is stale: run architecture/defs/build_recipe_schema.py')
    else:
        TARGET.write_text(text, newline='\n')
        print(f'wrote {TARGET}')
