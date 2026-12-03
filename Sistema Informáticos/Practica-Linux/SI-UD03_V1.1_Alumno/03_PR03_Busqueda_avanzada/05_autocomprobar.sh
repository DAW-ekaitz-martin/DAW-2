# Copiar TODO en Bash. No modifica el laboratorio.
(
cd "${PR03:?Prepara PR03 primero}" || exit 1
ok=0; total=0
check() { total=$((total+1)); if "$@"; then printf 'OK %s\n' "$2"; ok=$((ok+1)); else printf 'REVISAR %s\n' "$2"; fi; }
hash_ok() { test -f "$1" && test "$(LC_ALL=C sort "$1" | sha256sum | cut -d ' ' -f1)" = "$2"; }
numeric() { test -f "$1" && test "$(tr -d '[:space:]' < "$1")" = "$2"; }
check hash_ok informes/nombres.txt 5e4c4408dc967c40d02e7ffb94d28eae84b7faeea62b299c3bb53a50f63fb116
check hash_ok informes/profundidad.txt 87fd8beca8772835d003f82a03d71bbe6598ca7bbdd5db26282eac58d418fb69
check hash_ok informes/antiguos.txt e248af7e63eba4f8c1076c4aa38226bae7e7e65fe21304af46c5afeb371c4160
check hash_ok informes/nuevos.txt 2b54045417964d1be98d21390277c957f6f8065660bf9a52e4961c7540ad2642
check hash_ok informes/grandes.txt 3d7bb8c4f5d66e1c18020e934c94e25340b74927957c70b8e838258f7cdea43a
check hash_ok informes/enlaces.txt f2d62d637d83394caf8e7ba27f06577519d37d148a46dbe4e563bf4ceeead5ae
check hash_ok informes/privados.txt f54cc75e7539ceb3d556b3dc0db6ec996281734dc3063bde89be8f181e34e01d
check hash_ok informes/inodos.txt b848e69474183e9cbd1d6ead78972bb28b62eb632f4f5bbded55ea23d385182a
check hash_ok informes/seleccion.txt 8fb08a456c15332db5b53bf455fb214dfd62a710222b2836aa0f3f52196612ab
check hash_ok informes/riesgos.txt 92bd0de83c3b3819e0cdb056fc22fcdb323564fba318abe68c1b78e874f835ab
check numeric informes/total.txt 2
printf "Estado final: %s/%s. No equivale a la nota.\n" "$ok" "$total"
)
