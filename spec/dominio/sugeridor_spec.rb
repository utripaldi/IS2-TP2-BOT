require 'spec_helper'
require_relative '../../app/dominio/detalles_omdb'
require_relative '../../app/dominio/sugerencia_detallada'
require_relative '../../app/dominio/sugeridor'
require_relative '../../app/dominio/sugerencias_likes'
require_relative '../../app/dominio/usuario'
require_relative '../../app/puertos/puerto_api'
require_relative '../../app/puertos/puerto_ia'

describe Sugeridor do
  let(:puerto_api) { instance_double(PuertoApi) }
  let(:puerto_ia) { instance_double(PuertoIA) }
  let(:sugeridor) { described_class.new(puerto_api, puerto_ia) }
  let(:usuario) { Usuario.new(nombre: 'Ana', email: 'ana@mail.com', chat_id: '1') }

  it 'informa el error cuando la API no devuelve sugerencias' do
    allow(puerto_api).to receive(:obtener_sugerencias).and_return(nil)
    expect(sugeridor.para(usuario)).to eq(Mensajes.mensaje_sugerencias_error)
  end

  it 'renderiza las sugerencias obtenidas' do
    item = SugerenciasLikes::Item.new(titulo: 'Inception', tipo: 'pelicula', likes: 2)
    allow(puerto_api).to receive(:obtener_sugerencias).and_return(SugerenciasLikes.new(items: [item]))
    expect(sugeridor.para(usuario)).to include('💡 Sugerencias por likes', 'Inception')
  end

  it 'traduce la sinopsis de una sugerencia detallada' do
    detalles = DetallesOmdb.new(director: 'Nolan', actores: 'DiCaprio', sinopsis: 'Original')
    sugerencia = SugerenciaDetallada.new(titulo: 'Inception', genero: 'Accion', anio: 2010, detalles_omdb: detalles)
    allow(puerto_api).to receive(:obtener_sugerencias).and_return(sugerencia)
    allow(puerto_ia).to receive(:traducir_al_espanol).with('Original').and_return('Traducida')
    expect(sugeridor.para(usuario)).to include('Traducida')
  end

  it 'conserva la sinopsis original si la traduccion esta vacia' do
    detalles = DetallesOmdb.new(director: 'Nolan', actores: 'DiCaprio', sinopsis: 'Original')
    sugerencia = SugerenciaDetallada.new(titulo: 'Inception', genero: 'Accion', anio: 2010, detalles_omdb: detalles)
    allow(puerto_api).to receive(:obtener_sugerencias).and_return(sugerencia)
    allow(puerto_ia).to receive(:traducir_al_espanol).and_return('  ')
    expect(sugeridor.para(usuario)).to include('Original')
  end
end
