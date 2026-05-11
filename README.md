# mise-ovhcloud-cli

A [mise](https://github.com/jdx/mise) plugin for the [OVHcloud CLI](https://github.com/ovh/ovhcloud-cli).

This plugin manages the installation of `ovhcloud-cli` using the vfox-style Lua hooks architecture.

## Dependencies

- `mise` >= 2024.11.x
- Any OS supported by `ovhcloud-cli`

## Installation

Add this plugin to your `mise` configuration:

```bash
mise plugin add ovhcloud-cli https://github.com/pAkalpa/mise-ovhcloud-cli.git
```

## Usage

Install the latest version of `ovhcloud-cli`:

```bash
mise install ovhcloud-cli@latest
```

Set it as the global version:

```bash
mise use -g ovhcloud-cli@latest
```

Set it for your current project:

```bash
mise use ovhcloud-cli@latest
```

Once installed, you can use the `ovhcloud` command.

## Development

1.Install pre-commit hooks (optional but recommended):

```bash
mise run install-hooks # Or hk install
```

2.Link your plugin for local testing:

```bash
mise plugin link --force ovhcloud-cli .
```

3.Run tests:

```bash
mise run test
```

4.Run linting:

```bash
mise run lint
```

5.Run full CI suite:

```bash
mise run ci
```

## License

MIT
