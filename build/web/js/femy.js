/**
 * femy.js — JavaScript del lado del cliente para todos los módulos.
 * Proyecto Femy — GA7-220501096-AA2-EV02
 * Autor: Jhon Eider Andrés García Botero
 */

// =============================================
// TOGGLE CONTRASEÑA
// =============================================
function alternarContrasena(idCampo, boton) {
    const campo = document.getElementById(idCampo);
    if (!campo) return;
    const esPass = campo.type === 'password';
    campo.type = esPass ? 'text' : 'password';
    boton.textContent = esPass ? '🙈' : '👁';
}

// =============================================
// VALIDACIÓN EN VIVO DE CONTRASEÑA
// =============================================
function validarContrasenaEnVivo(valor) {
    const reqL = document.getElementById('reqLongitud');
    const reqM = document.getElementById('reqMayuscula');
    const reqN = document.getElementById('reqNumero');
    if (reqL) reqL.classList.toggle('cumplido', valor.length >= 8);
    if (reqM) reqM.classList.toggle('cumplido', /[A-Z]/.test(valor));
    if (reqN) reqN.classList.toggle('cumplido', /[0-9]/.test(valor));
}

// =============================================
// VALIDACIÓN DE COINCIDENCIA DE CONTRASEÑAS
// =============================================
function validarCoincidencia() {
    const c1  = document.getElementById('contrasena')?.value || '';
    const c2  = document.getElementById('confirmacion')?.value || '';
    const msg = document.getElementById('mensajeCoincidencia');
    if (!msg) return;
    if (c2.length === 0) { msg.textContent = ''; return; }
    if (c1 === c2) {
        msg.textContent = '✓ Las contraseñas coinciden';
        msg.style.color = 'var(--exito)';
    } else {
        msg.textContent = '✗ Las contraseñas no coinciden';
        msg.style.color = 'var(--error)';
    }
}
document.getElementById('confirmacion')?.addEventListener('input', validarCoincidencia);

// =============================================
// ACCORDION DE AJUSTES
// =============================================
function alternarAjuste(idCuerpo) {
    const cuerpo  = document.getElementById(idCuerpo);
    const seccion = cuerpo?.closest('.ajuste-seccion');
    if (!cuerpo || !seccion) return;
    const abierto = cuerpo.classList.contains('visible');
    // Cerrar todos
    document.querySelectorAll('.ajuste-cuerpo.visible').forEach(el => {
        el.classList.remove('visible');
        el.closest('.ajuste-seccion')?.classList.remove('abierta');
    });
    // Abrir el seleccionado si estaba cerrado
    if (!abierto) {
        cuerpo.classList.add('visible');
        seccion.classList.add('abierta');
    }
}

// =============================================
// SELECCIÓN DE SÍNTOMA (UI) EN SINTOMA.JSP
// =============================================
function seleccionarSintoma(idSintoma) {
    const input = document.getElementById('sintomaSeleccionado');
    if (input) input.value = idSintoma;
    document.querySelectorAll('.sintoma-card').forEach(c => {
        c.classList.toggle('seleccionado', c.dataset.id === String(idSintoma));
    });
    const panel = document.getElementById('panelRegistrar');
    if (panel) panel.style.display = 'block';
}

// =============================================
// ANIMACIÓN DE BARRAS DE ANÁLISIS
// =============================================
function animarBarras() {
    document.querySelectorAll('.barra-fill[data-ancho]').forEach(b => {
        setTimeout(() => { b.style.width = b.dataset.ancho; }, 300);
    });
}
window.addEventListener('load', animarBarras);

// =============================================
// ANIMACIÓN DE BARRA DE CICLO
// =============================================
function animarBarra(idBarra, porcentaje) {
    const barra = document.getElementById(idBarra);
    if (barra) setTimeout(() => { barra.style.width = porcentaje + '%'; }, 400);
}

// =============================================
// NAVEGACIÓN DEL CALENDARIO (POST a /calendario)
// =============================================
function cambiarMes(anio, mes) {
    let nuevoMes  = mes;
    let nuevoAnio = anio;
    const delta = parseInt(event.currentTarget?.dataset?.delta || 0);
    nuevoMes += delta;
    if (nuevoMes > 12) { nuevoMes = 1;  nuevoAnio++; }
    if (nuevoMes < 1)  { nuevoMes = 12; nuevoAnio--; }
    window.location.href = contextPath + '/calendario?anio=' + nuevoAnio + '&mes=' + nuevoMes;
}

// =============================================
// CONFIRMAR ELIMINACIÓN
// =============================================
function confirmarEliminar(mensaje) {
    return confirm(mensaje || '¿Estás segura de que deseas eliminar este registro?');
}

// =============================================
// MOSTRAR TOAST MANUAL
// =============================================
function mostrarToast(mensaje, tipo) {
    const existente = document.querySelector('.toast-manual');
    if (existente) existente.remove();
    const toast = document.createElement('div');
    toast.className = 'toast toast-' + (tipo || 'exito') + ' toast-manual';
    toast.textContent = mensaje;
    document.body.appendChild(toast);
    setTimeout(() => {
        toast.style.opacity = '0';
        toast.style.transition = 'opacity 0.3s';
        setTimeout(() => toast.remove(), 300);
    }, 3200);
}

// =============================================
// FILTRO DE ARTÍCULOS EN AUTOCUIDADO (cliente)
// =============================================
function filtrarArticulos(categoria, boton) {
    document.querySelectorAll('.chip-cat').forEach(c => c.classList.remove('activo'));
    boton.classList.add('activo');
    document.querySelectorAll('.articulo-card').forEach(card => {
        const cat = card.dataset.categoria || '';
        card.style.display = (categoria === 'todo' || cat === categoria) ? 'block' : 'none';
    });
}

// =============================================
// CONTEXTO PATH (inyectado desde JSP)
// =============================================
var contextPath = contextPath || '';
