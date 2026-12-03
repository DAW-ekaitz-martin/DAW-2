# Pegar en misma terminal Bash. Solo lectura. No calcula nota.
if ! pr05_ready; then echo 'STOP: laboratorio no localizado'; else
(
cd "$PR05" || exit 1
n=0; total=0
check() { local label=$1; shift; ((total+=1)); if "$@" >/dev/null 2>&1; then echo "OK: $label"; ((n+=1)); else echo "REVISAR: $label"; fi; }
match_hash() { [[ -f $1 && $(sha256sum -- "$1" | cut -d' ' -f1) == "$2" ]]; }
link_ok() { [[ -L datos/servicio/actual.conf && $(readlink datos/servicio/actual.conf) == config-v2.conf && datos/servicio/actual.conf -ef datos/servicio/config-v2.conf && datos/servicio/config-copia.conf -ef datos/servicio/config-v2.conf && ! -L datos/servicio/config-copia.conf ]]; }
check 'Acceso actual y enlace duro conservados' link_ok
check 'Informe errores.txt' match_hash informes/errores.txt 45898debf4ebbe8ce4133a1a17b3359ecd3180f889130cda48a25b453ed4174b
check 'Copia de errores.txt' cmp -s informes/errores.txt rescate/errores.txt
check 'Informe servidores.txt' match_hash informes/servidores.txt 3cfe06bdbbb9385f1dbf2078f413a77fbbda646372db17a39ad278defcb80d0a
check 'Copia de servidores.txt' cmp -s informes/servidores.txt rescate/servidores.txt
check 'Informe prioridad.txt' match_hash informes/prioridad.txt 3455a54445cb26e8dfe385ce42effc3e6cbfaacb72d7b868d5462d7517904b2d
check 'Copia de prioridad.txt' cmp -s informes/prioridad.txt rescate/prioridad.txt
check 'Informe documentos.txt' match_hash informes/documentos.txt 581f9c566a816ba363da5868cc428b7c1d68649c0b15f6489beb148092abe54f
check 'Copia de documentos.txt' cmp -s informes/documentos.txt rescate/documentos.txt
check 'Documento con espacio recuperado' cmp -s 'datos/docs/Guia activa.TXT' 'rescate/documentos/Guia activa.TXT'
check 'Inventario recuperado' cmp -s datos/docs/inventario.txt rescate/documentos/inventario.txt
only_docs() { [[ $(find rescate/documentos -mindepth 1 -maxdepth 1 | wc -l) == 2 ]]; }
check 'Selección sin archivos sobrantes' only_docs
check 'Informe de particiones presente' test -s informes/particiones.txt
check 'Informe de almacenamiento presente' test -s informes/almacenamiento.txt
inactive() { ! mountpoint -q montaje; }
check 'Punto de montaje inactivo' inactive
free_loop() { local x; x=$(losetup -j "$PR05/disco.img" 2>/dev/null) && [[ -z $x ]]; }
check 'Imagen sin asociación loop' free_loop
printf 'Estado final: %s/%s comprobaciones. No equivale a una nota.\n' "$n" "$total"
echo 'Los dos informes de almacenamiento se corrigen manualmente: su presencia no prueba las operaciones.'
)
fi
