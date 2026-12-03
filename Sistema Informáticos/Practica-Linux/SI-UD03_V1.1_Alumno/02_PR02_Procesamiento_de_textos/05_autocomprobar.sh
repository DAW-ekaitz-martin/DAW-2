# Copiar TODO en la terminal, tras completar la práctica.
(
cd "${PR02:?Primero prepara PR02}" || exit 1
ok=0; total=0
check() { total=$((total+1)); if "$@"; then printf 'OK   %s\n' "$2"; ok=$((ok+1)); else printf 'REVISAR   %s\n' "$2"; fi; }
hash_ok() { test -f "$1" && test "$(sha256sum "$1" | cut -d ' ' -f1)" = "$2"; }
contains() { test -f "$1" && grep -qF "$2" "$1"; }
check hash_ok informes/turnos.txt 3ce6b8dac2ec4400c2aee36c8559203aab2802e11943f9e0120e1b5804fbe23e
check hash_ok informes/tiempos.txt 99b296acd62c5dbc67450ec4e0aacd85792d4f6f331f1f3e12777a349314cba9
check hash_ok informes/servidores_error.txt 2b9340f48a3dbcf731a646ec9eb94d02eed4704e82d6873461bbb02972daf717
check hash_ok informes/ids.txt 3d2193fb1a0defdeba12b0451b422ac15634ee0068d3ae767b1f01ee7218660b
check hash_ok informes/prioridad.txt b1e2476d71e42f99a882c666d7696217995585fe07d535d5b0314445558666c7
check hash_ok informes/codigos.txt d94b5260b609998e2629183f35f96abeb8907379468d3da135ab0ca3185a7cf4
check hash_ok informes/errores.txt 8e5630340ec7678c3df2b950bdd17733a4aeaded06c1c670d5a738a1b92db6d2
check hash_ok informes/urgentes.txt 33ceccbe45de207a05284a46d19eb71b8af1d3fb940b871ea1f14831a0e6804d
numeric() { test -f "$1" && test "$(cat "$1" | tr -d '[:space:]')" = "$2"; }
check numeric informes/total.txt 10
check numeric informes/total_servidores.txt 3
check contains pruebas/salida.txt datos/incidencias.txt
check contains pruebas/error.txt noexiste.txt
check contains pruebas/error.txt noexiste2.txt
check contains pruebas/ambas.txt datos/incidencias.txt
check contains pruebas/ambas.txt noexiste.txt
check contains pruebas/ambas.txt noexiste2.txt
check contains pruebas/union.txt datos/incidencias.txt
check contains pruebas/union.txt noexiste.txt
check numeric pruebas/contador.txt 2
printf 'Estado final: %s/%s. No equivale a la nota.\n' "$ok" "$total"
)
