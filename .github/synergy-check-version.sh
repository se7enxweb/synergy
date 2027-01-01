#!/usr/bin/env bash
# The version in Kernel.php and the newest changelog heading are the same, and a release carries the version it is named after.
# BRANCH and TITLE are the branch name and the title of the pull request; both are empty for a push.
set -u
kernel=src/Symfony/Component/HttpKernel/Kernel.php
value() { sed -nE "s/^ *public const $1 = '?([^';]*)'?;.*/\1/p" "$kernel"; }
version=$(value VERSION); major=$(value MAJOR_VERSION); minor=$(value MINOR_VERSION); release=$(value RELEASE_VERSION); failed=0
same() { if [ "$2" = "$3" ]; then echo "ok: $1 is $2"; else echo "::error::$1 is '$2', expected '$3'"; failed=1; fi; }
same 'Kernel::VERSION' "$version" "$major.$minor.$release"
same 'Kernel::VERSION_ID' "$(value VERSION_ID)" "$(printf '%d%02d%02d' "$major" "$minor" "$release")"
same 'The newest heading in the changelog' "$(sed -nE 's/^(## |\* )([0-9]+\.[0-9]+\.[0-9]+) \(.*/\2/p' "CHANGELOG-$major.$minor.md" | head -n 1)" "$version"
for name in "${BRANCH:-}" "${TITLE:-}"; do
    wanted=$(printf '%s' "$name" | sed -nE 's/^(release-v?|(Updated: )?Version )([0-9]+\.[0-9]+\.[0-9]+)$/\3/p')
    [ -z "$wanted" ] || same "Kernel::VERSION for \"$name\"" "$version" "$wanted"
done
exit $failed
