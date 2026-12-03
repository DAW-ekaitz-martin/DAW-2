//PARTE A
class Presupuesto {
    constructor(codigo, email, material, cantidad, calidad, acabados, entrega) {
        this.codigo = codigo;
        this.email = email;
        this.material = material;
        this.cantidad = cantidad;
        this.calidad = calidad;
        this.acabados = acabados;
        this.entrega = entrega;
    }

    /*get material(){
        return this.material;
    }
    get cantidad() {
        return this.cantidad;
    }
    get calidad() {
        return this.calidad;
    }
    get acabados() {
        return this.calidad;
    }*/

    calcularTarifas(material) {
        if(material === "pla") {
            return 0.10;
        } else if (material === "resina") {
            return 0.25;
        }
        return 0.15;
    }

    calcularAcabados(acabados) {
        if(acabados === "lijado") {
            return 6;
        } else if (acabados === "pintado") {
            return 9;
        } else if(acabados === "ambos"){
            return 15;
        }
        return 0;
    }

    calcularEnvios(entrega) {
        if(entrega === domicilio) {
            return 8;
        }
        return 0;
    }


    calcularPrecio() {
        let total = material * gramos;
        if(this.calidad === "alta") {
            let extra = total*0.25;
            total += extra;
        }
        if(this.cantidad >= 400) {
            let extra = total*0.10;
            total -= extra;
        }
        total +=this.calcularAcabados(this.acabados);
        total +=this.calcularEnvios(this.entrega);
        return total.toFixed(2);
    }
}
class Pedido extends Presupuesto{
    constructor(codigo, email, material, cantidad, calidad, acabados, entrega, importe) {
        super(codigo, email, material, cantidad, calidad, acabados, entrega);
        this.importe = importe;
    }

}

let pedidos = [];

//VALIDACION
const formPedido = document.getElementById("formPedido");
const checkLijado = document.getElementById("lijado");
const checkPintado = document.getElementById("pintado");
const inputCodigo = document.getElementById("codigo");
const inputCorreo = document.getElementById("correo");
const inputCorreo2 = document.getElementById("correo2");
const selectCalidad = document.getElementById("calidad");
const selectMaterial = document.getElementById("material");
const inputGramos = document.getElementById("gramos");
const entrega = document.getElementById("entrega");
const direccion = document.getElementById("direccion");
const pPrevia = document.getElementById("previa");
const mensaje = document.getElementById("mensaje");
const resumen = document.getElementById("resumen");
const tablePedidos = document.getElementById("pedidos");


function codigoValido(codigo) {
    return /3d-^[A-Z]{2}-\d{3}$/.test(codigo);
}
function validarCantidad(gramos) {
    if(gramos >= 20 && gramos <=800) {
        return true;
    }
    return false;
}
function normalizarCorreo(texto) {
  return texto.trim().toLowerCase();
}

function aplicarReglasPropias() {
    const tipoEntrega = entrega.value;
    const condigoEntrega = inputCodigo.value.trim();
  // Los correos deben coincidir (el error va en correo2)
  if (inputCorreo2.value.trim() !== "" &&
      normalizarCorreo(inputCorreo2.value) !== normalizarCorreo(inputCorreo2.value)) {
    inputCorreo2.setCustomValidity("Los dos correos no coinciden.");
  }

  //Codigo repetido
  if (pedidos.some(c => c.codigo === condigoEntrega)) {
    inputCodigo.setCustomValidity(`Ya hay una cita para el código ${condigoEntrega}.`);
  }
  // Dirección obligatoria con recogida (mínimo 8 caracteres tras trim)
  if (tipoEntrega === "envio" && direccion.value.trim().length < 10) {
    direccion.setCustomValidity("Escribe la dirección de recogida (al menos 8 caracteres).");
  }
}
function actualizarDireccion() {
    const tipoEntrega = entrega.value;
    if (tipoEntrega === "envio") {
        direccion.disabled = false;
        direccion.required = true;
    } else {
        direccion.disabled = true;
        direccion.required = false;
        direccion.value = "";
        direccion.setCustomValidity("");
    }
}

//Comportamiento del formulario:

// C.1 · precio estimado mientras se rellena
function actualizarPrevia() {
    const codigo = inputCodigo.value;
    const correo = inputCorreo.value;
    const correo2 = inputCorreo2.value;
    const material = selectMaterial.value;
    const gramos = inputGramos.value;
    const calidad = selectCalidad.value;
    if (material === "" || gramos === "" || calidad === "") {
        pPrevia.textContent = "Precio estimado: —";
        return;
    }
}