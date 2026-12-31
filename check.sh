#!/bin/bash
# inside the container: inside.sh <line> <name> <extra require json> ; tree at /src, before/after in /m
set -u
W=$GITHUB_WORKSPACE
export COMPOSER_NO_INTERACTION=1
l=$1; php -r 'echo "PHP ",PHP_VERSION,"\n";'
mk(){ # name composerfile extra-json
 rm -rf /tmp/$1 2>/dev/null; mkdir -p /tmp/$1/syn /tmp/$1/app; cp -r $W/src/$l/. /tmp/$1/syn/; cp $2 /tmp/$1/syn/composer.json
 php -r '$l=$argv[1];$x=json_decode($argv[3],true)?:[];$r=["name"=>"acme/app","repositories"=>[["type"=>"path","url"=>$argv[2]."/syn","options"=>["symlink"=>true,"versions"=>["se7enxweb/synergy"=>"$l.x-dev"]]]],"require"=>["se7enxweb/synergy"=>"$l.x-dev"]+$x,"minimum-stability"=>"dev","prefer-stable"=>true,"config"=>["allow-plugins"=>["symfony/flex"=>true]]];file_put_contents($argv[2]."/app/composer.json",json_encode($r,JSON_PRETTY_PRINT|JSON_UNESCAPED_SLASHES));' $l /tmp/$1 "$3"; }
up(){ (cd /tmp/$1/app; shift; composer update --no-dev --no-progress "$@" > /tmp/o 2>&1; e=$?; [ $e = 0 ] || grep -v '^$' /tmp/o | cut -c1-300 | tail -14; echo "update exit $e"; [ -f composer.lock ] && php -r 'foreach(json_decode(file_get_contents("composer.lock"),true)["packages"] as $p) if(preg_match("#email-validator|lexer|twig/|flex|html5#",$p["name"])) echo "   ",$p["name"]," ",$p["version"],"\n";'); }
t(){ php $W/src/$l/.github/synergy-check-mail.php /tmp/$1/app 2>&1 | cut -c1-240 | head -4; }
shift
for c in "$@"; do echo "--- $l $c"; case $c in
 before) mk a $W/$l/before.json '{}'; up a; t a;;
 after) mk b $W/$l/after.json '{}'; up b; t b;;
 ours) mk c $W/$l/after.json '{"se7enxweb/email-validator":"^3.2"}'; up c; t c;;
 both) mk d $W/$l/after.json '{"se7enxweb/email-validator":"^3.2","egulias/email-validator":"^4.0"}'; up d;;
 pinned) mk e $W/$l/after.json '{"doctrine/lexer":"^2.0"}'; up e;;
 pinnedours) mk f $W/$l/after.json '{"doctrine/lexer":"^2.0","se7enxweb/email-validator":"^3.2"}'; up f; t f;;
 existing) mk g $W/$l/before.json '{"doctrine/lexer":"^2.0","symfony/flex":"^2.4","doctrine/annotations":"^1.14 || ^2.0"}'; up g
   cp $W/$l/after.json /tmp/g/syn/composer.json; sed -i 's/"doctrine\/lexer": "^2.0"/"doctrine\/lexer": "^2.0 || ^3.0"/' /tmp/g/app/composer.json; echo "then full update, lexer 2 only in the lock:"; up g; t g;;
esac; done
