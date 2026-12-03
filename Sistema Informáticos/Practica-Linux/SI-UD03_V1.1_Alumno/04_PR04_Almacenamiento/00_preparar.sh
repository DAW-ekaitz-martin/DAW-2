# Pegar todo en Bash. No ejecutar en otra shell ni como proceso separado.
pr04_ready() {
  [[ ${PR04:-} == /tmp/SI-PR04.* && -d $PR04 && -f $PR04/.pr04 && -f $PR04/disco.img && ! -L $PR04/disco.img && -d $PR04/montaje && ! -L $PR04/montaje && -d $PR04/informes && ! -L $PR04/informes ]]
}
pr04_guard() {
  pr04_ready && [[ ${LOOP:-} =~ ^/dev/loop[0-9]+$ && ${PART:-} == "${LOOP}p1" && -b $LOOP && -b $PART ]] &&
  [[ $(losetup -n -O BACK-FILE "$LOOP" 2>/dev/null) == "$PR04/disco.img" ]] &&
  [[ $(lsblk -dn -o PKNAME "$PART" 2>/dev/null) == "${LOOP##*/}" ]] || { echo 'STOP: destino no verificado'; return 1; }
}
pr04_unmounted() {
  pr04_guard || return 1
  local m
  m=$(lsblk -nr -o MOUNTPOINTS "$LOOP") || return 1
  [[ -z ${m//[[:space:]]/} ]] && ! mountpoint -q "$PR04/montaje" || { echo 'STOP: dispositivo montado'; return 1; }
}
pr04_attach() {
  pr04_ready && [[ -z ${LOOP:-} ]] && ! mountpoint -q "$PR04/montaje" || return 1
  local used
  used=$(losetup -j "$PR04/disco.img") || return 1
  [[ -z $used ]] || { echo 'STOP: imagen ya asociada'; return 1; }
  LOOP=$(losetup --find --show --partscan "$PR04/disco.img") || return 1
  PART="${LOOP}p1"
  if command -v udevadm >/dev/null; then udevadm settle --timeout=5 || true; fi
  pr04_guard && lsblk "$LOOP"
}
pr04_format() {
  pr04_unmounted || return 1
  local tipo rc=0
  tipo=$(blkid -p -s TYPE -o value "$PART" 2>/dev/null) || rc=$?
  [[ ( $rc == 0 || $rc == 2 ) && -z $tipo ]] || { echo 'STOP: particion no vacia o no verificable; no formatear'; return 1; }
  echo "mkfs.ext4 -L DATOS $PART"
  mkfs.ext4 -L DATOS "$PART"
}
pr04_mount() {
  pr04_unmounted || return 1
  [[ ${1:-} == rw || ${1:-} == ro ]] || { echo 'Indica rw o ro'; return 1; }
  echo "mount -t ext4 -o $1 $PART $PR04/montaje"
  mount -t ext4 -o "$1" "$PART" "$PR04/montaje" && findmnt --mountpoint "$PR04/montaje"
}
pr04_umount() {
  pr04_guard || return 1
  [[ $(findmnt -n -o SOURCE --mountpoint "$PR04/montaje") == "$PART" ]] || { echo 'STOP: montaje no verificado'; return 1; }
  cd "$PR04" && umount "$PR04/montaje"
}
pr04_fsck() {
  pr04_unmounted || return 1
  echo "e2fsck -f -n $PART"
  e2fsck -f -n "$PART"
}
pr04_release() {
  pr04_ready && [[ ${LOOP:-} =~ ^/dev/loop[0-9]+$ ]] && [[ $(losetup -n -O BACK-FILE "$LOOP" 2>/dev/null) == "$PR04/disco.img" ]] || { echo 'STOP: loop no verificado'; return 1; }
  local m
  m=$(lsblk -nr -o MOUNTPOINTS "$LOOP") || return 1
  [[ -z ${m//[[:space:]]/} ]] && ! mountpoint -q "$PR04/montaje" || { echo 'STOP: montaje activo'; return 1; }
  losetup -d "$LOOP" || return 1
  LOOP= PART=
  echo 'Loop liberado'
}
if [[ -n ${LOOP:-} ]]; then
  echo 'STOP: libera el loop anterior antes de preparar otro laboratorio.'
elif PR04=$(mktemp -d /tmp/SI-PR04.XXXXXX) && cd "$PR04" && mkdir informes montaje && truncate -s 64M disco.img && touch .pr04; then
  LOOP= PART=
  printf 'UUID=ejemplo /mnt/datos ext4 defaults,noauto 0 2\n' > fstab.ejemplo
  cat > inventario.ejemplo <<'DATOS'
SIMULADO: NAME TYPE FSTYPE MOUNTPOINTS
vda disk
vda1 part ext4 /
vda15 part vfat /boot/efi
vda16 part ext4 /boot
DATOS
  cat > particiones.ejemplo <<'DATOS'
SIMULADO: Disk disco.img: 64 MiB, 131072 sectores de 512 bytes
Disklabel type: gpt
Device      Start    End Sectors Size Type
disco.img1   2048 131038  128991  63M Linux filesystem
DATOS
  cat > chequeo.ejemplo <<'DATOS'
SIMULADO (basado en prueba real de Killercoda):
/dev/loop0p1 ext4 rw; lectura y escritura correctas
/dev/loop0p1 ext4 ro; touch: Read-only file system
Pass 1: Checking inodes, blocks, and sizes
Pass 2: Checking directory structure
Pass 3: Checking directory connectivity
Pass 4: Checking reference counts
Pass 5: Checking group summary information
DATOS: 12/16128 files (8.3% non-contiguous), 2050/16123 blocks
DATOS
  printf 'ENTORNO PR04 LISTO: %s\n' "$PR04"
else echo 'ERROR: no se pudo preparar el laboratorio'; fi
