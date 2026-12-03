# Copiar TODO este bloque y pegarlo en la terminal Bash de Killercoda.
# Cada ejecución crea un laboratorio NUEVO; no borra ninguno anterior.
if PR01=$(mktemp -d "$HOME/SI-UD03-PR01.XXXXXX"); then
  if PR01="$PR01" bash -e <<'PR01_SETUP'
    cd "$PR01"
    mkdir entrada temporal laboratorio incidencias
    mkdir entrada/sub laboratorio/vacio incidencias/real
    mkdir laboratorio/antiguo laboratorio/reciente
    printf 'Version antigua\n' > laboratorio/antiguo/version.txt
    printf 'Version reciente\n' > laboratorio/reciente/version.txt
    touch -t 202401010900 laboratorio/antiguo/version.txt
    touch -t 202401020900 laboratorio/reciente/version.txt
    printf 'Manual de operaciones\n' > entrada/manual.txt
    printf 'Inventario de equipos\n' > 'entrada/Inventario TI.txt'
    printf 'Configuracion interna\n' > entrada/.config
    printf 'Proyecto A\n' > entrada/proyectoA.txt
    printf 'Proyecto B: documentacion de pruebas\n' > entrada/proyectoB.txt
    printf 'Anexo\n' > entrada/sub/anexo.txt
    touch -t 202401010900 entrada/manual.txt
    touch -t 202401020900 entrada/proyectoA.txt
    touch -t 202401030900 entrada/proyectoB.txt
    printf 'Borrador 1\n' > temporal/doc1.tmp
    printf 'Borrador 2\n' > temporal/doc2.tmp
    touch temporal/script1 temporal/script2 temporal/script10 temporal/conservar.txt
    mkdir temporal/obsoleto
    touch temporal/obsoleto/resto.tmp
    printf 'Contenido compartido\n' > laboratorio/original.txt
    printf 'Servicio activo\n' > incidencias/real/estado.txt
    ln -s estado.txt incidencias/acceso
PR01_SETUP
  then
    cd "$PR01"
    printf '\nENTORNO PR01 LISTO: %s\n' "$PR01"
    ls -a
  else
    printf '\nERROR: no se ha completado la preparacion. Repite el bloque.\n'
  fi
else
  printf '\nERROR: no se pudo crear el laboratorio. Reabre Killercoda.\n'
fi
