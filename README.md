# yamlcheck-all

One command to check every YAML file in a repo. Built for ssh config
inventories and other hand-edited trees where a stray tab or a repeated
key quietly breaks the deploy.

## What it checks

- tab characters inside a line
- CRLF endings and trailing whitespace
- indentation that is not a multiple of two spaces
- repeated keys at the same indent level
- mapping lines with no `:`
- unbalanced double quotes
- empty `.yml` / `.yaml` files

## Usage

```sh
bin/yamlcheck                    # scan the current directory
bin/yamlcheck ~/ssh-inventory    # scan one tree
bin/yamlcheck -f json .          # machine readable
```

Exit codes: `0` clean, `1` findings, `2` bad usage.

## Sample

```
$ bin/yamlcheck ~/ssh-inventory
/home/me/ssh-inventory/hosts.yml:12: tab character in line
/home/me/ssh-inventory/hosts.yml:19: repeated key 'port' at indent 2
2 issue(s) in 1 file(s)
```

## Layout

- `bin/yamlcheck` entry point
- `lib/yaml_scan.sh` discovery and checks
- `lib/yaml_emit.sh` text and json reporters
- `tests/run_tests.sh` fixture driven tests

## Caveats

- structural checker, not a full YAML parser
- anchors, aliases and block scalars are not resolved
- `.git` is skipped, every other `.yml` and `.yaml` is read

## Tests

```sh
tests/run_tests.sh
```
