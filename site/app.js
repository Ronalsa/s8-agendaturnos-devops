// Consulta la ruta de verificación y muestra el estado general del servicio.
async function verificarServicio() {
  const indicador = document.getElementById('indicador');
  const detalle = document.getElementById('detalle-estado');
  try {
    const respuesta = await fetch('verificacion.html', { cache: 'no-store' });
    const texto = await respuesta.text();
    const estado = (texto.match(/estado:\s*(\w+)/) || [])[1];
    const version = (texto.match(/version:\s*([\d.]+)/) || [])[1] || '-';
    if (!respuesta.ok || estado !== 'operativo') {
      throw new Error('HTTP ' + respuesta.status);
    }
    indicador.textContent = 'Operativo';
    indicador.className = 'indicador ok';
    detalle.textContent = 'verificacion.html respondió HTTP ' + respuesta.status +
      ' · versión ' + version + ' · ' + new Date().toLocaleTimeString('es-CL');
  } catch (error) {
    indicador.textContent = 'Sin respuesta';
    indicador.className = 'indicador error';
    detalle.textContent = 'No fue posible confirmar el estado (' + error.message + ').';
  }
}

// Formulario de demostración: valida los campos, pero no envía ni guarda datos.
document.getElementById('formulario').addEventListener('submit', (evento) => {
  evento.preventDefault();
  const datos = new FormData(evento.target);
  document.getElementById('mensaje-formulario').textContent =
    'Solicitud simulada: ' + datos.get('especialidad') + ', ' + datos.get('centro') +
    ', ' + datos.get('fecha') + ' (' + datos.get('bloque') + '). No se enviaron datos.';
});

verificarServicio();