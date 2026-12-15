#!/bin/sh
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for app in lab-cpp lab-go; do
    printf '1\n2\n\n3\n\n4\n5\n\n6\n7\n8\n9\n10\n3\nUnknown\n0\n' |
        "./$app" > "$tmp/$app.out"
    # Сравниваем содержимое таблиц без разделителей и отступов.
    sed 's/|/ /g;s/[[:space:]]\+/ /g;s/^ //;s/ $//' "$tmp/$app.out" > "$tmp/$app"
done
diff -u "$tmp/lab-go" "$tmp/lab-cpp"
echo 'Результаты C++ и Go совпадают'
