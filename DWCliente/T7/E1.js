const parrafo = document.getElementById('parrafo');
/*alert('Hola');
confirm('¿Continuar?');
prompt('Tu nombre');
window.open('ayuda.html', '_blank');
window.print();*/
function actualizarEstado() {
    const ancho = window.innerWidth;
    const alto = window.innerHeight;
    parrafo.textContent = 'Tamaño: ' + ancho + 'x' + alto;
}
actualizarEstado();
setInterval(actualizarEstado, 2000);