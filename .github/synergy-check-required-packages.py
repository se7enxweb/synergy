#!/usr/bin/env python3
"""Every package that a replaced component requires has to be in the root composer.json.

The root package replaces the components, so Composer never reads their own composer.json:
a package that only a component names does not reach an application. For each replaced
component, everything under "require" must be in the root's "require" or "replace",
or in EXCEPTIONS with the reason why an application can do without it.
"""
import json
import pathlib
import sys

EXCEPTIONS = {
    "async-aws/ses": "only the Amazon mail transport uses it; named under suggest",
    "composer/package-versions-deprecated": "a helper of ocramius/proxy-manager, which brings what it needs",
    "ext-dom": "only HtmlSanitizer uses it; named under suggest",
    "ext-intl": "only Emoji uses it; named under suggest",
    "ext-ldap": "only Ldap uses it; named under suggest",
    "monolog/monolog": "only the Monolog bridge uses it, and symfony/monolog-bundle brings it; named under suggest",
    "nikic/php-parser": "only JsonStreamer uses it; named under suggest",
    "ocramius/proxy-manager": "only lazy services use it; named under suggest",
    "revolt/event-loop": "only Tui uses it; named under suggest",
    "symfony/amqp-messenger": "its code is in this tree",
    "symfony/doctrine-messenger": "its code is in this tree",
    "symfony/polyfill-php84": "the lines that name it need PHP 8.4",
    "symfony/redis-messenger": "its code is in this tree",
}

# our own packages that stand in for others, which they provide
STAND_INS = {"egulias/email-validator": "se7enxweb/email-validator", "twig/twig": "se7enxweb/twig"}

root_dir = pathlib.Path(__file__).resolve().parent.parent
root = json.loads((root_dir / "composer.json").read_text())
require, replace, suggest = root["require"], root["replace"], root.get("suggest", {})
known = set(require) | set(replace)
failures, components = [], 0

for path in sorted((root_dir / "src").rglob("composer.json")):
    if {"Tests", "Fixtures", "vendor"} & set(path.relative_to(root_dir).parts):
        continue
    component = json.loads(path.read_text())
    if component.get("name") not in replace:
        continue
    components += 1
    for package in component.get("require", {}):
        if package in known or STAND_INS.get(package) in known:
            continue
        # symfony/contracts holds all the contracts packages
        if package.endswith("-contracts") and "symfony/contracts" in known:
            continue
        if package not in EXCEPTIONS:
            failures.append(f"{component['name']} requires {package}, the root composer.json does not")
        elif "named under suggest" in EXCEPTIONS[package] and package not in suggest:
            failures.append(f"{package} ({component['name']}) is not under suggest")

if not components:
    failures.append("no replaced component was found")
if failures:
    print("FAIL\n  " + "\n  ".join(failures))
    sys.exit(1)
print(f"PASS: the packages required by {components} replaced components are all provided for")
