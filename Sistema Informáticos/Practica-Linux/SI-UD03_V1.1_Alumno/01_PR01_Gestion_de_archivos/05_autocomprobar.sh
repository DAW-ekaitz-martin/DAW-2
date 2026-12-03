#!/usr/bin/env bash
# DESPUES de terminar los ejercicios: ejecuta cd "$PR01" y pega todo este bloque.
# OK = requisito satisfecho; NO = revisa el requisito. No altera archivos.
(
  n=0; total=0
  check(){ total=$((total+1)); if "$@"; then n=$((n+1)); printf 'OK   %s\n' "$*"; else printf 'NO   %s\n' "$*"; fi; }
  if [[ ! -d entrada || ! -d laboratorio || ! -d incidencias ]]; then printf 'Situate en la raiz PR01.\n'; exit 1; fi
  check test -f empresa/documentacion/manual.txt
  check cmp -s entrada/manual.txt empresa/documentacion/manual.txt
  check test -f 'empresa/documentacion/inventario.txt'
  check test ! -e 'entrada/Inventario TI.txt'
  check test -f empresa/proyectos/proyectoA.txt
  check test -f empresa/proyectos/proyectoB.txt
  check test -f empresa/backup/sub/anexo.txt
  check test ! -e temporal/doc1.tmp
  check test ! -e temporal/doc2.tmp
  check test ! -e temporal/script1
  check test ! -e temporal/script2
  check test -f temporal/script10
  check test -f temporal/conservar.txt
  check test ! -e temporal/obsoleto
  check test -f laboratorio/duro.txt
  check test ! -e laboratorio/original.txt
  check test -L laboratorio/simbolico.txt
  check test ! -e laboratorio/simbolico.txt
  check cmp -s incidencias/acceso incidencias/real/estado.txt
  check test -L incidencias/acceso
  check test -f empresa/entrega/manual.txt
  check test -f empresa/entrega/inventario.txt
  check test -f empresa/entrega/proyectoB.txt
  check test -L empresa/entrega/estado
  check cmp -s empresa/entrega/estado incidencias/real/estado.txt
  check test -f empresa/entrega/revision.txt
  check test ! -s empresa/entrega/revision.txt
  check grep -qx 'Version reciente' laboratorio/antiguo/version.txt
  check test ! -e laboratorio/reciente/version.txt
  check test ! -e laboratorio/vacio
  check grep -qx 'Contenido compartido' laboratorio/duro.txt
  check grep -qx 'Servicio activo' incidencias/real/estado.txt
  check cmp -s entrada/proyectoA.txt empresa/proyectos/proyectoA.txt
  check cmp -s entrada/proyectoB.txt empresa/proyectos/proyectoB.txt
  check cmp -s entrada/sub/anexo.txt empresa/backup/sub/anexo.txt
  check cmp -s empresa/documentacion/manual.txt empresa/entrega/manual.txt
  check cmp -s empresa/documentacion/inventario.txt empresa/entrega/inventario.txt
  check cmp -s empresa/proyectos/proyectoB.txt empresa/entrega/proyectoB.txt
  shopt -s nullglob dotglob
  entries=(empresa/entrega/*)
  check test "${#entries[@]}" -eq 5
  printf '\nEstado final: %s/%s comprobaciones. No equivale a la nota.\n' "$n" "$total"
  [[ $n == "$total" ]]
)
