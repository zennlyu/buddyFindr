#!/usr/bin/env python3
"""Structural checks for api/openapi.yaml.

This is deliberately dependency-light: it validates the parts of the contract
that agents and generated clients rely on, without pulling a full linter:

  * OpenAPI 3.x document with non-empty paths
  * unique operationId on every operation
  * every local $ref resolves
  * required security schemes are declared
  * no unimplemented "TODO" markers in operation summaries

Full response-schema validation belongs to a later batch (TASK_POOL INFRA-01).
"""

from __future__ import annotations

import sys
from pathlib import Path

try:
    import yaml
except ImportError:  # pragma: no cover
    sys.exit("pyyaml is required: pip install pyyaml")

ROOT = Path(__file__).resolve().parent.parent
CONTRACT = ROOT / "api" / "openapi.yaml"
HTTP_METHODS = {"get", "post", "put", "delete", "patch", "head", "options", "trace"}


def walk_refs(node, path=""):
    if isinstance(node, dict):
        for key, value in node.items():
            if key == "$ref" and isinstance(value, str):
                yield path, value
            else:
                yield from walk_refs(value, f"{path}/{key}")
    elif isinstance(node, list):
        for i, value in enumerate(node):
            yield from walk_refs(value, f"{path}/{i}")


def resolve(doc, ref):
    if not ref.startswith("#/"):
        return True  # external refs are out of scope here
    node = doc
    for part in ref[2:].split("/"):
        part = part.replace("~1", "/").replace("~0", "~")
        if not isinstance(node, dict) or part not in node:
            return False
        node = node[part]
    return True


def main() -> int:
    if not CONTRACT.exists():
        print(f"missing contract: {CONTRACT}", file=sys.stderr)
        return 1
    doc = yaml.safe_load(CONTRACT.read_text())
    issues: list[str] = []

    version = str(doc.get("openapi", ""))
    if not version.startswith("3."):
        issues.append(f"expected OpenAPI 3.x, got {version!r}")

    paths = doc.get("paths") or {}
    if not paths:
        issues.append("no paths defined")

    operation_ids: dict[str, str] = {}
    operation_count = 0
    for path, item in paths.items():
        if not isinstance(item, dict):
            issues.append(f"{path}: path item is not a mapping")
            continue
        for method, op in item.items():
            if method.lower() not in HTTP_METHODS or not isinstance(op, dict):
                continue
            operation_count += 1
            op_id = op.get("operationId")
            if not op_id:
                issues.append(f"{method.upper()} {path}: missing operationId")
            elif op_id in operation_ids:
                issues.append(
                    f"duplicate operationId {op_id!r}: "
                    f"{operation_ids[op_id]} and {method.upper()} {path}"
                )
            else:
                operation_ids[op_id] = f"{method.upper()} {path}"
            if "TODO" in str(op.get("summary", "")):
                issues.append(f"{method.upper()} {path}: summary contains TODO")
            # Every JSON 200 payload must be the StandardResponse envelope,
            # except the dependency-free health probes.
            ok = (op.get("responses") or {}).get("200")
            if isinstance(ok, dict) and path not in ("/healthz", "/readyz"):
                schema = (
                    ((ok.get("content") or {}).get("application/json") or {}).get("schema")
                )
                if isinstance(schema, dict):
                    direct = str(schema.get("$ref", "")).endswith("/StandardResponse")
                    all_of = schema.get("allOf")
                    enveloped = direct or (
                        isinstance(all_of, list)
                        and any(
                            isinstance(part, dict)
                            and str(part.get("$ref", "")).endswith("/StandardResponse")
                            for part in all_of
                        )
                    )
                    if not enveloped:
                        issues.append(
                            f"{method.upper()} {path}: 200 schema is not wrapped "
                            "in StandardResponse"
                        )

    for path, ref in walk_refs(doc):
        if not resolve(doc, ref):
            issues.append(f"dangling $ref at {path}: {ref}")

    schemes = (doc.get("components") or {}).get("securitySchemes") or {}
    for required in ("bearerAuth", "fcSign"):
        if required not in schemes:
            issues.append(f"missing security scheme: {required}")

    schemas = (doc.get("components") or {}).get("schemas") or {}
    if issues:
        print(f"contract_lint: {len(issues)} issue(s)", file=sys.stderr)
        for issue in issues:
            print(f"  - {issue}", file=sys.stderr)
        return 1

    print(
        f"contract_lint: OK — OpenAPI {version}, {len(paths)} paths, "
        f"{operation_count} operations, {len(schemas)} schemas, "
        f"{len(operation_ids)} unique operationIds"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
