"""Check the integrations against the published Cut Profile schema.

The recipe names each measurement by hand, in three languages. If the vocabulary gains, loses or
renames one, a table would leave it out without any error, so this compares the two lists.

    python check.py                 downloads the schema from agiofit.org
    python check.py <schema.json>   uses a local copy
"""

import json
import pathlib
import re
import sys
import urllib.request

import jsonschema

HERE = pathlib.Path(__file__).resolve().parent
SCHEMA = "https://agiofit.org/schemas/v0.3/cut-profile.schema.json"
LANGUAGES = 3


def load_schema(argv):
    if len(argv) > 1:
        return json.loads(pathlib.Path(argv[1]).read_text(encoding="utf-8"))
    with urllib.request.urlopen(SCHEMA, timeout=30) as response:
        return json.load(response)


def vocabulary(schema):
    measurements = schema["properties"]["sizes"]["items"]["properties"]["finished_measurements"]
    return set(measurements["propertyNames"]["anyOf"][0]["enum"])


def problems(schema):
    code = (HERE / "shopify" / "agio-fit.liquid").read_text(encoding="utf-8")
    known = vocabulary(schema)
    tables = re.findall(r'assign rows = "(.*?)"', code)
    if len(tables) != LANGUAGES:
        yield f"expected {LANGUAGES} lists of measurements, found {len(tables)}"
    for number, table in enumerate(tables, 1):
        rows = [row.split("=") for row in table.split("|")]
        names = [row[0] for row in rows]
        for name in sorted(known - set(names)):
            yield f"list {number}: {name} is missing"
        for name in sorted(set(names) - known):
            yield f"list {number}: {name} is not in the schema"
        for name in sorted({n for n in names if names.count(n) > 1}):
            yield f"list {number}: {name} appears twice"
        for row in rows:
            if len(row) != 3 or not all(part.strip() for part in row):
                yield f"list {number}: {row[0]} needs a label and a place to measure"

    example = json.loads((HERE / "shopify" / "example-shirt.json").read_text(encoding="utf-8"))
    for error in jsonschema.Draft202012Validator(schema).iter_errors(example):
        yield f"example-shirt.json: {error.json_path}: {error.message}"


def main():
    schema = load_schema(sys.argv)
    found = list(problems(schema))
    for problem in found:
        print(problem)
    if found:
        raise SystemExit(1)
    print(f"{len(vocabulary(schema))} measurements in {LANGUAGES} languages match {schema['$id']}")


if __name__ == "__main__":
    main()
