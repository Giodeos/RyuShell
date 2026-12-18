#!/usr/bin/env fish
set d (dirname (realpath (status filename)))
set c $d/Themes/astronaut.conf
set bg (string match -r "^BackgroundPlaceholder=\"(.*)\"" < $c)[2]
test -z "$bg"; and set bg (string match -r "^Background=\"(.*)\"" < $c)[2]
set col (matugen image $d/$bg --dry-run --json hex --source-color-index 0 2>/dev/null | jq -r ".colors | (.primary.light // .light.primary // .primary.default // .primary) | (.color? // .)")
if not string match -qr "^#[0-9A-Fa-f]{6}\$" -- "$col"
    echo "No pude obtener el color de $bg"
    exit 1
end
sed -i -e "s|^LoginButtonBackgroundColor=.*|LoginButtonBackgroundColor=\"$col\"|" -e "s|^HighlightBorderColor=.*|HighlightBorderColor=\"$col\"|" $c
echo "Acento: $col (tomado de $bg)"
