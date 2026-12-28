# process-of-elimination

A CLI tool that lets you perform process of elimination on any CSV data.

![screenshot](docs/screenshot.png)

## Features

- Shuffling based on the Fisher–Yates algorithm
- Bun compile based builds
- CI builds for Linux and MacOS

## Usage

Download the binary for your system from releases, put it on your $PATH.

```bash
poe --help
Interactively choose one item from CSV list.

Usage: poe (-d <data> | -f <file>)

Flags:
  -d, --data      Comma separated list of items
  -f, --file      CSV file containing items
  -h, --help      Print help
  -v, --version   Print version

If both -f and -d are passed, -d takes priority.
```

## Running locally

This project uses [devenv](https://devenv.sh) for its development environment.

```bash
git clone https://github.com/first-uninteresting-username/process-of-elimination
cd process-of-elimination
devenv shell
```

In order to build, run `bun run build`.

If you just want to test a small change, run `bun src/index.ts`.

## Built with

- Bun 1.5

## How it works

Your CSV input is taken and converted into a list.

Then the list is shuffled and you are offered each item.
You choose whether to delete it. After going through the entire list, the process repeats.
It stops when there's only one item left.

## AI usage

- `AGENTS.md` is AI written
- `devenv.nix` is AI written

## Credits

- [Wikipedia article on Fisher–Yates shuffle](https://en.wikipedia.org/wiki/Fisher%E2%80%93Yates_shuffle)

## License

This project is licensed under the [GNU GPL v3.0](LICENSE).
