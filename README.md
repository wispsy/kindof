<table>
  <tr>
    <td><img src="https://raw.githubusercontent.com/wispsy/kindof/main/docs/assets/kindof-avatar.png" width="75" alt="" /></td>
    <td>
      <h1>kindof</h1>
      <a href="https://pypi.org/project/kindof/"><img src="https://img.shields.io/pypi/v/kindof" alt="PyPI" /></a>
      <a href="https://pypi.org/project/kindof/"><img src="https://img.shields.io/pypi/pyversions/kindof" alt="Supported Python versions" /></a>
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

```shell
python -m pip install kindof
```

## Quickstart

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

See [the API guide](docs/api.md) for the complete result model and schema
mapping, and [the examples](docs/examples.md) for more usage patterns.

## Releasing

Releases are published to PyPI through GitHub Actions using trusted publishing.
The repository's `pypi` environment supplies the OIDC authorization; no PyPI
token is stored in the repository. To publish a release:

1. Confirm the version in `pyproject.toml`.
2. Create and publish a GitHub release whose tag is exactly `v<version>` (for
   example, `v0.1.0`).
3. The release workflow checks the tag against the package metadata, builds and
   validates the source distribution and wheel, and publishes both to PyPI.
