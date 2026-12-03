# Pegar todo en Bash. No ejecutar en otra shell ni como proceso separado.
pr05_ready() {
  [[ ${PR05:-} == /tmp/SI-PR05.* && -d $PR05 && -f $PR05/.pr05 && -f $PR05/disco.img && ! -L $PR05/disco.img && -d $PR05/montaje && ! -L $PR05/montaje && -d $PR05/informes && ! -L $PR05/informes ]]
}
pr05_guard() {
  pr05_ready && [[ ${PR05_LOOP:-} =~ ^/dev/loop[0-9]+$ && ${PR05_PART:-} == "${PR05_LOOP}p1" && -b $PR05_LOOP && -b $PR05_PART ]] &&
  [[ $(losetup -n -O BACK-FILE "$PR05_LOOP" 2>/dev/null) == "$PR05/disco.img" ]] &&
  [[ $(lsblk -dn -o PKNAME "$PR05_PART" 2>/dev/null) == "${PR05_LOOP##*/}" ]] || { echo 'STOP: destino no verificado'; return 1; }
}
pr05_unmounted() {
  pr05_guard || return 1
  local m
  m=$(lsblk -nr -o MOUNTPOINTS "$PR05_LOOP") || return 1
  [[ -z ${m//[[:space:]]/} ]] && ! mountpoint -q "$PR05/montaje" || { echo 'STOP: dispositivo montado'; return 1; }
}
pr05_attach() {
  pr05_ready && [[ -z ${PR05_LOOP:-} ]] && ! mountpoint -q "$PR05/montaje" || return 1
  local used
  used=$(losetup -j "$PR05/disco.img") || return 1
  [[ -z $used ]] || { echo 'STOP: imagen ya asociada'; return 1; }
  PR05_LOOP=$(losetup --find --show --partscan "$PR05/disco.img") || return 1
  PR05_PART="${PR05_LOOP}p1"
  if command -v udevadm >/dev/null; then udevadm settle --timeout=5 || true; fi
  pr05_guard && lsblk "$PR05_LOOP"
}
pr05_format() {
  pr05_unmounted || return 1
  local tipo
  local rc=0
  tipo=$(blkid -p -s TYPE -o value "$PR05_PART" 2>/dev/null) || rc=$?
  [[ ( $rc == 0 || $rc == 2 ) && -z $tipo ]] || { echo "STOP: partición no vacía o no verificable; no formatear"; return 1; }
  echo "mkfs.ext4 -L RESCATE $PR05_PART"
  mkfs.ext4 -L RESCATE "$PR05_PART"
}
pr05_mount() {
  pr05_unmounted || return 1
  [[ ${1:-} == rw || ${1:-} == ro ]] || { echo 'Indica rw o ro'; return 1; }
  echo "mount -t ext4 -o $1 $PR05_PART $PR05/montaje"
  mount -t ext4 -o "$1" "$PR05_PART" "$PR05/montaje" && findmnt --mountpoint "$PR05/montaje"
}
pr05_umount() {
  pr05_guard || return 1
  [[ $(findmnt -n -o SOURCE --mountpoint "$PR05/montaje") == "$PR05_PART" ]] || { echo 'STOP: montaje no verificado'; return 1; }
  cd "$PR05" && umount "$PR05/montaje"
}
pr05_fsck() {
  pr05_unmounted || return 1
  echo "e2fsck -f -n $PR05_PART"
  e2fsck -f -n "$PR05_PART"
}
pr05_release() {
  pr05_ready && [[ ${PR05_LOOP:-} =~ ^/dev/loop[0-9]+$ ]] && [[ $(losetup -n -O BACK-FILE "$PR05_LOOP" 2>/dev/null) == "$PR05/disco.img" ]] || { echo 'STOP: loop no verificado'; return 1; }
  local m
  m=$(lsblk -nr -o MOUNTPOINTS "$PR05_LOOP") || return 1
  [[ -z ${m//[[:space:]]/} ]] && ! mountpoint -q "$PR05/montaje" || { echo 'STOP: montaje activo'; return 1; }
  losetup -d "$PR05_LOOP" || return 1
  PR05_LOOP= PR05_PART=
  echo 'Loop liberado'
}
if [[ -n ${PR05_LOOP:-} ]]; then
  echo 'STOP: libera primero el loop de esta práctica.'
elif PR05=$(mktemp -d /tmp/SI-PR05.XXXXXX) && cd "$PR05" && mkdir -p datos/{docs,archivo,logs,servicio} informes rescate/documentos montaje && truncate -s 64M disco.img && touch .pr05; then
  PR05_LOOP= PR05_PART=
  export LC_ALL=C
  cat > datos/logs/turno1.log <<'EOF'
INC001;SRV01;ERROR;Disco lleno;90
INC002;SRV02;INFO;ERRORCODE 12;5
INC003;SRV03;WARN;Latencia;30
INC004;SRV02;error;Fallo acceso;120
INC005;SRV01;ERROR;Cola bloqueada;45
INC006;SRV04;INFO;Fin;8
EOF
  cat > datos/logs/turno2.log <<'EOF'
INC007;SRV03;ERROR;Servicio caido;75
INC008;SRV01;INFO;ERROR previo resuelto;7
INC009;SRV02;ERROR;Sin espacio;110
INC010;SRV04;WARN;Disco lento;50
INC011;SRV03;error;Fallo de red;15
INC012;SRV05;INFO;Fin;3
EOF
  printf 'Runbook vigente: reinicio controlado\n' > 'datos/docs/Guia activa.TXT'
  printf 'Inventario vigente: SRV01 SRV02 SRV03\n' > datos/docs/inventario.txt
  printf 'Borrador; no publicar\n' > datos/docs/borrador.txt
  printf 'Version antigua\n' > datos/archivo/guia.txt
  printf 'Nota publica\n' > datos/docs/publico.txt
  printf 'Configuracion activa v2\n' > datos/servicio/config-v2.conf
  ln datos/servicio/config-v2.conf datos/servicio/config-copia.conf
  ln -s config-v1.conf datos/servicio/actual.conf
  chmod 640 'datos/docs/Guia activa.TXT' datos/docs/inventario.txt datos/archivo/guia.txt
  chmod 644 datos/docs/borrador.txt datos/docs/publico.txt
  touch -d '10 days ago' datos/archivo/guia.txt datos/docs/borrador.txt
  cat > contingencia.txt <<'EOF'
DATOS SIMULADOS, NO EVIDENCIA REAL. Disco GPT 64 MiB; partición 63 MiB; ext4 etiqueta RESCATE.
Montaje rw: copia y lectura correctas; montaje ro: Read-only file system al crear un archivo.
e2fsck: cinco fases completadas; no se notifican inconsistencias; estado 0.
EOF
  echo "ENTORNO PR05 LISTO: $PR05"
else echo 'ERROR: no se pudo preparar el laboratorio'; fi
