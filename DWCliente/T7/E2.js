const parrafo = document.getElementById('parrafo');
alert('Bienvenidos a mi web!')
const pregunta = confirm('Desea continuar?');
if(pregunta) {
    const nombre = prompt('Cómo te llamas?: ');
    if(nombre === null) {
        parrafo.textContent = `El usuario es anónimo`;
    } else {
        parrafo.textContent = `Mi nombre es ${nombre}`;
    }
    
} else {
    parrafo.textContent = `El usuario es anónimo`;
}