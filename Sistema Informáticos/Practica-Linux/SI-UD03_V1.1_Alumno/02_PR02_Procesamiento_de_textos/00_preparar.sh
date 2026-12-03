# Copiar TODO este archivo en Bash. No requiere sudo.
if PR02=$(mktemp -d "$HOME/SI-PR02.XXXXXX") && cd "$PR02"; then
  export PR02
  if PR02="$PR02" bash -e <<'PR02_SETUP'
  cd "$PR02"
  mkdir datos informes pruebas
  cat > datos/incidencias.txt <<'DATOS'
INC001;SRV01;ERROR;Disco lleno;90
INC002;SRV02;INFO;Inicio;5
INC003;SRV01;WARN;Espacio bajo;30
INC004;SRV03;ERROR;Fallo acceso;60
INC005;SRV02;INFO;Copia correcta;10
INC006;SRV01;ERROR;Disco lleno;120
INC007;SRV03;WARN;Latencia;45
INC008;SRV04;error;Red caída;20
INC009;SRV02;INFO;ERRORCODE interno;15
INC010;SRV03;ERROR;Servicio caído;100
DATOS
cat > datos/servidores.txt <<'DATOS'
SRV03
srv01
SRV02
SRV03
SRV04
SRV01
DATOS
cat > datos/tiempos.txt <<'DATOS'
90
5
30
60
10
120
45
20
15
100
DATOS
cat > datos/turno.txt <<'DATOS'
Turno mañana
Turno tarde
DATOS
for n in {1..80}; do printf 'Registro de auditoria %03d\n' "$n"; done > datos/auditoria.txt
PR02_SETUP
  then
    printf 'ENTORNO PR02 LISTO: %s\n' "$PR02"
  else
    echo 'ERROR: preparacion incompleta; vuelve a pegar el bloque completo.'
  fi
else
  echo 'ERROR: no se pudo crear o abrir el laboratorio.'
fi
