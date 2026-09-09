# data-sync-sh

Copying a dataset with rsync is easy. Knowing the copy on disk still
matches the source is the part that gets skipped. This repo wraps rsync,
drops a checksum manifest next to the data, and fails loudly when a file
drifts.

```
git clone https://github.com/v2859v/data-sync-sh
cd data-sync-sh
```

## What it does

- reads `remote`, `local_root`, `checksum` and `exclude` from `config/sync.yaml`
- mirrors with `rsync -a --partial`, excluding the comma separated patterns
- writes `.data-sync.sha256` in the local root after each pull
- verifies every file before printing `sync ok`
- `--dry-run` prints the rsync command and exits without copying
- `--verify-only` re-checks the local tree with no remote contact

## Usage

```
bin/data-sync --dry-run
bin/data-sync
bin/data-sync --verify-only
```

## Edge cases

- missing manifest exits 3 instead of pretending the tree is clean
- an unsupported `checksum` value exits 2 before any copy starts
- excludes are split on commas, so keep patterns free of commas
- a failed verify leaves the manifest in place for a second look
- the manifest itself is skipped when hashing the tree
- `--dry-run` needs no rsync binary; a real sync does

## Tests

```
make test
```

The tests build a throwaway tree, hash it, tamper with one file and
expect the verify step to fail. `make lint` runs `bash -n` and shellcheck.
