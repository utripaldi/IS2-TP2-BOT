require 'spec_helper'
require_relative '../../app/dominio/errores'
require_relative '../../app/dominio/novedad'
require_relative '../../app/dominio/novedades'
require_relative '../../app/puertos/puerto_api'

describe Novedades do
  let(:puerto) { instance_double(PuertoApi) }
  let(:caso_de_uso) { described_class.new(puerto) }
  let(:novedad) { Novedad.new(codigo: 'P1', titulo: 'Titanic', tipo: 'pelicula', anio: 1997) }

  it 'obtiene las novedades directamente del puerto' do
    allow(puerto).to receive(:obtener_novedades).and_return([novedad])
    expect(caso_de_uso.para).to eq([novedad])
  end

  it 'devuelve lista vacia cuando no hay novedades' do
    allow(puerto).to receive(:obtener_novedades).and_return([])
    expect(caso_de_uso.para).to eq([])
  end

  it 'propaga el error de la API' do
    allow(puerto).to receive(:obtener_novedades).and_raise(ApiError)
    expect { caso_de_uso.para }.to raise_error(ApiError)
  end
end
