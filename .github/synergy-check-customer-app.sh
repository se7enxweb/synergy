#!/usr/bin/env bash
# Installs Synergy the way a customer does and uses it: a small application that
# requires only se7enxweb/synergy runs one command, answers one request and sends
# one mail, in production and in dev mode.
#
# The package comes from the given checkout. Composer copies it as it copies a
# published archive, so files that the archive leaves out are missing here too.
# Composer's security check stays on.
#
# Usage: .github/synergy-check-customer-app.sh <checkout> <version, e.g. 7.3.x-dev> <new directory>
set -eu

[ $# = 3 ] || { echo "Usage: $0 <checkout> <version> <new directory>" >&2; exit 2; }
checkout=$(cd "$1" && pwd)
version=$2
app=$3
[ ! -e "$app" ] || { echo "$app exists already" >&2; exit 2; }

mkdir -p "$app"
cp -R "$checkout/.github/synergy-customer-app/." "$app"
cd "$app"
cat > composer.json <<JSON
{
    "name": "acme/app",
    "repositories": [{"type": "path", "url": "$checkout", "options": {"symlink": false, "versions": {"se7enxweb/synergy": "$version"}}}],
    "require": {"se7enxweb/synergy": "$version"},
    "autoload": {"psr-4": {"App\\\\": "src/"}},
    "minimum-stability": "dev",
    "prefer-stable": true
}
JSON
composer update --no-dev --no-interaction --no-progress

failed=0
result() {
    if [ "$1" = 0 ]; then
        echo "ok      $APP_ENV: $2"
    else
        failed=1
        echo "FAILED  $APP_ENV: $2"
        tail -n 20 "$3"
    fi
}

for mode in prod:0 dev:1; do
    export APP_ENV=${mode%:*} APP_DEBUG=${mode#*:}

    r=0; php bin/console about > command.txt 2>&1 || r=$?
    result $r "console about" command.txt

    # the page starts without the cache of the command
    if [ -e var ]; then mv var "var.command-$APP_ENV"; fi
    php -S 127.0.0.1:8099 -t public public/index.php > server.txt 2>&1 &
    server=$!
    sleep 2
    for page in "hello:hello from" "mail:mail sent"; do
        code=$(curl -s -m 60 -o page.txt -w '%{http_code}' "http://127.0.0.1:8099/${page%%:*}") || true
        r=0; { [ "$code" = 200 ] && grep -q "^${page#*:}" page.txt; } || r=1
        result $r "page /${page%%:*}, HTTP $code" server.txt
    done
    kill $server
    wait $server 2>/dev/null || true
    r=0; grep -qs '^To: customer@example.com' "sent-mail-$APP_ENV.txt" || r=1
    result $r "the mail reaches the mail program" server.txt
done

exit $failed
