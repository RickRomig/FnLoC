#!/bin/sh
# Run after building fnloc and lloc.
set -eu
file=$(mktemp "${TMPDIR:-/tmp}/fnloc.XXXXXX")
trap 'rm -f "$file"' EXIT
trap 'exit 1' HUP INT TERM

check() {
    cat > "$file"
    report=$(./fnloc "$file")
    total=$(printf '%s\n' "$report" | awk '/^Total Program LOC:/ {print $NF}')
    lines=$(./lloc "$file" | awk '/^Lines of code for / {print $NF}')
    if [ "$total" != "$1" ] || [ "$lines" != "$1" ]; then
        echo "$2: expected $1 lines, fnloc counted $total and lloc counted $lines" >&2
        exit 1
    fi
}

check 2 'multi-line and single-line enums' <<'C'
typedef enum {
    NewLine, NewLineNC,
    PosComment, CppComment, Comment
} STATETYPE;
typedef enum { NotFunction, PosFunction, IsFunction } FNSTATETYPE;
C

check 3 'array layouts' <<'C'
int a[] = { 1, 2, 3 };
int b[] = { 1, 2,
    3 };
int c[] = {
    1, 2,
    3
};
C

check 4 'nested initializers, comments and literals' <<'C'
int matrix[][2] =
{
    { 1, 2 },
    { 3, 4 }
};
char brackets[] = {
    '}', '{', '\''
};
const char *text[] = {
    "}", /* } */
    "\"{", // {
    "end"
};
int next;
C

printf '%s\n' "$report" | grep -q 'does not contain function code'

printf '/* tag */ enum color {\n    RED, GREEN, BLUE\n};' | check 1 'no final newline'

check 3 'local array in a function' <<'C'
int first(void)
{
    int values[] = {
        1, 2, 3
    };
    return values[0];
}
C
printf '%s\n' "$report" | grep -Eq '^Number of functions: +1$'
printf '%s\n' "$report" | grep -Eq '^Function LOC: +3$'

check 6 'struct fields and a function returning an enum' <<'C'
struct pair {
    int x;
    int y;
};
enum color { RED, BLUE };
enum color get_color(void)
{
    return RED;
}
C
printf '%s\n' "$report" | grep -Eq '^Number of functions: +1$'
printf '%s\n' "$report" | grep -Eq '^Function LOC: +2$'
