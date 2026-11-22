require 'spec_helper'
require_relative '../../app/adaptadores/mapeador_sugerencias_api'

describe MapeadorSugerenciasApi do
  let(:datos_detallada) do
    [{ codigo: 'P1', titulo: 'Inception', genero: 'Ciencia Ficción', anio: 2010,
       tipo: 'pelicula', director: 'Christopher Nolan', actores: 'Leonardo DiCaprio', sinopsis: 'Trama' }]
  end
  let(:datos_clima) { [{ codigo: 'P1', titulo: 'Inception', tipo: 'pelicula', clima: 'lluvia_hoy' }] }
  let(:datos_likes) { [{ codigo: 'P1', titulo: 'Inception', tipo: 'pelicula', likes: 10 }] }

  it 'devuelve SugerenciasVacias cuando el input es nil o vacio' do
    expect(described_class.desde_json(nil)).to be_a(SugerenciasVacias)
    expect(described_class.desde_json([])).to be_a(SugerenciasVacias)
  end

  it 'devuelve SugerenciaDetallada cuando el hash contiene director' do
    sug = described_class.desde_json(datos_detallada)
    expect(sug).to be_a(SugerenciaDetallada)
    expect(sug.titulo).to eq('Inception')
    expect(sug.director).to eq('Christopher Nolan')
  end

  it 'devuelve SugerenciasClima cuando los datos contienen clima' do
    sug = described_class.desde_json(datos_clima)
    expect(sug).to be_a(SugerenciasClima)
    expect(sug.clima).to eq('lluvia_hoy')
  end

  it 'devuelve SugerenciasLikes cuando los datos son por likes' do
    sug = described_class.desde_json(datos_likes)
    expect(sug).to be_a(SugerenciasLikes)
    expect(sug.items.first.likes).to eq(10)
  end

  it 'retorna el mismo objeto si ya es de dominio' do
    detalles = DetallesOmdb.new(director: 'D', actores: 'A', sinopsis: 'S')
    detallada = SugerenciaDetallada.new(titulo: 'T', genero: 'G', anio: 2020, detalles_omdb: detalles)
    expect(described_class.desde_json(detallada)).to eq(detallada)
  end
end
