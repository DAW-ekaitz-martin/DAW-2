# Copiar TODO en Bash; no ejecutar como proceso separado.
if PR03=$(mktemp -d "$HOME/SI-PR03.XXXXXX"); then
export PR03
if cd "$PR03" && PR03="$PR03" bash -e <<'PR03_SETUP'
umask 022
mkdir -p datos/ventas/2025 datos/ti datos/archivo informes
printf 'publico\n' > datos/manual.txt
printf 'confidencial\n' > datos/ventas/Informe.TXT
printf 'ventas\n' > datos/ventas/informe.txt
printf 'historico\n' > datos/ventas/2025/informe.txt
printf 'registro\n' > datos/ti/evento.log
printf 'antiguo\n' > datos/archivo/evento.log
printf 'referencia\n' > datos/referencia.dat
printf 'privado\n' > datos/ti/privado.txt
printf 'ejecutable\n' > datos/ti/run.sh
printf 'secreto\n' > datos/.oculto
truncate -s 2M datos/ventas/volumen.bin
truncate -s 1536 datos/ti/medio.bin
truncate -s 512 datos/archivo/bloque.bin
truncate -s 1G datos/archivo/virtual.bin
chmod 600 datos/ti/privado.txt
chmod 755 datos/ti/run.sh
chmod 644 datos/manual.txt datos/ventas/Informe.TXT datos/ventas/informe.txt datos/ventas/2025/informe.txt
ln datos/manual.txt datos/archivo/manual_copia.txt
ln -s ../manual.txt datos/ti/acceso
# Fechas relativas: atime/mtime controlables; ctime no se puede retroceder así.
touch -a -m -d '5 days ago' datos/archivo/evento.log
touch -a -m -d '2 days ago' datos/referencia.dat
touch -a -m -d '2 hours ago' datos/ti/evento.log
touch -a -m -d '10 minutes ago' datos/ventas/informe.txt
PR03_SETUP
then printf 'ENTORNO PR03 LISTO: %s\n' "$PR03"; else printf 'ERROR: vuelve a copiar el script completo\n'; fi
else printf 'ERROR: no se pudo crear el laboratorio\n'; fi
