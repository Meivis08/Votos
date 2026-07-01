const BASE_URL = 'https://votos-mvp-ucv-default-rtdb.firebaseio.com';
const distritos = ['Ate', 'Miraflores', 'San Isidro', 'Comas', 'Surco'];

function generarRegistro(mesa, distrito) {
  return {
    mesa, distrito, usuario: 'personero', fechaHora: new Date().toISOString(),
    votosA: Math.floor(Math.random() * 150),
    votosB: Math.floor(Math.random() * 150),
    votosC: Math.floor(Math.random() * 150),
    blancos: Math.floor(Math.random() * 10),
    nulos: Math.floor(Math.random() * 10),
  };
}

async function seed() {
  for (let i = 0; i < distritos.length; i++) {
    const registro = generarRegistro(`M-00${i + 1}`, distritos[i]);
    registro.total = registro.votosA + registro.votosB + registro.votosC + registro.blancos + registro.nulos;
    const res = await fetch(`${BASE_URL}/conteos.json`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(registro),
    });
    console.log('Insertado:', registro.mesa, res.status);
  }
}
seed();
