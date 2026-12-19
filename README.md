<table>
  <tr>
    <td><img src="https://raw.githubusercontent.com/wispsy/kindof/main/docs/assets/kindof-avatar.png" width="75" alt="" /></td>
    <td>
      <h1>kindof</h1>
      <a href="https://github.com/wispsy/kindof/actions/workflows/native.yml"><img src="https://img.shields.io/badge/CI%20%F0%9F%8D%91-private-blue" alt="CI 🍑 | private" /></a>
      <a href="https://pypi.org/project/kindof/"><img src="https://img.shields.io/pypi/v/kindof" alt="pypi | version" /></a>
      <a href="#quickstart"><img src="https://img.shields.io/badge/python-3.11%2B-blue" alt="python | 3.11+" /></a>
    </td>
  </tr>
</table>

`kindof` provides a small, typed API for describing Python objects at runtime.
It is useful when an application needs stable metadata or a JSON-compatible
description without serializing an object's values directly.

The result exposes `type`, `fields`, `methods`, `signatures`, `annotations`, and
a recursive JSON-compatible `schema`. Instance fields, class fields,
properties, inherited members, and safely introspectable method signatures are
included. Unsupported or dynamic members are omitted.

## Installation

Kindof requires Python 3.11 or later and has no runtime dependencies.

```shell
python -m pip install kindof
```

## Quickstart

In a compatible [Evok](https://github.com/wispsy/evok) project, run
`ev add kindof` followed by `ev install`.

```python
from kindof import inspect


class User:
    name: str
    active: bool = True

    def greet(self, punctuation: str = "!") -> str:
        return f"{self.name}{punctuation}"


user = User()
user.name = "Ada"
result = inspect(user)

assert result.fields["name"].required is False
assert result.methods["greet"].signature == "(self, punctuation: str = '!') -> str"
assert result.schema["properties"]["name"] == {"type": "string"}
```

See [the API guide](https://github.com/wispsy/kindof/blob/main/docs/api.md) for the complete result model and schema
mapping, and [the examples](https://github.com/wispsy/kindof/blob/main/docs/examples.md) for more usage patterns.

## Development

Use Python 3.14 with Evok 0.8.0 and Evok Build 0.2.0 for the Wispsy Development Profile.
The `native` dependency group pins Peaches 0.7.0.

```shell
ev install --group native --group test
ev exec peaches test tests --backend native
ev build
```

The native Linux CI job replays the committed lock, compares test outcomes and
identities with the reference runner, and installs the wheel and source
distribution in separate environments. Independent CI uses pytest, Ruff, and mypy
and exercises the Python 3.11 runtime floor. See [changes for the next release](CHANGELOG.md).

## Releasing

Releases are published to PyPI through GitHub Actions using trusted publishing.
The repository's `pypi` environment supplies the OIDC authorization; no PyPI
token is stored in the repository. To publish a release:

1. Confirm the version in `pyproject.toml`.
2. Create and publish a GitHub release whose tag is exactly `v<version>` (for
   example, `v0.1.0`).
3. The release workflow checks the tag against the package metadata, builds and
   validates the source distribution and wheel, and publishes both to PyPI.
