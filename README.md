# dotsync-whitelist

Copy whitelisted dotfiles from one machine tree to another without dragging the whole home directory along. `bin/dotsync` reads `config/whitelist.json`, prints a plan, and only writes the entries you listed.

```
git clone https://github.com/osarigadino/dotsync-whitelist
cd dotsync-whitelist
./bin/dotsync plan --source ~ --target /mnt/newbox
./bin/dotsync apply --source ~ --target /mnt/newbox
```

Paths stay relative; entries with `..` or absolute paths are skipped with a warning. `list` prints the whitelist, `plan` is the default mode, and a second `apply` copies nothing because identical files are reported as `same`.

Tests: `bash tests/run_tests.sh`
