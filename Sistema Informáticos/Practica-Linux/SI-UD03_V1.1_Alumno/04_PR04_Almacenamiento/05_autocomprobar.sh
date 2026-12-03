# Pegar en la misma terminal Bash. Solo consulta.
if ! pr04_ready; then echo 'STOP: laboratorio no localizado'; else
  (cd "$PR04" || exit 1
  n=0
  for f in inventario montajes particiones formato montaje chequeo diagnostico; do
    if [[ -s informes/$f.txt ]]; then echo "OK $f.txt"; ((n+=1)); else echo "REVISAR $f.txt"; fi
  done
  echo "Informes no vacíos: $n/7 (no equivale a una nota)"
  if mountpoint -q montaje; then echo 'REVISAR: montaje activo'; else echo 'OK: punto de montaje inactivo'; fi
  if command -v losetup >/dev/null && asociados=$(losetup -j "$PR04/disco.img" 2>&1); then
    if [[ -n $asociados ]]; then printf 'REVISAR: imagen asociada: %s\n' "$asociados"; else echo 'OK: imagen sin loop asociado'; fi
  else echo 'No se pudo consultar los loops; registra la limitación'; fi
  )
fi
