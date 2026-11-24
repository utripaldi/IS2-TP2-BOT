require 'spec_helper'
require_relative '../../app/dominio/novedad'
require_relative '../../app/dominio/novedades'
require_relative '../../app/puertos/puerto_api'

describe Novedades do
  let(:puerto) { instance_double(PuertoApi) }
  let(:caso_de_uso) { described_class.new(puerto) }
  let(:novedad) { Novedad.new(codigo: 'P1', titulo: 'Titanic', tipo: 'pelicula', anio: 1997) }

  it 'formatea las novedades obtenidas' do
    allow(puerto).to receive(:obtener_novedades).and_return([novedad])
    expect(caso_de_uso.para).to include('🔔 🆕 Últimas novedades', '📽️ Titanic (1997)')
  end

  it 'informa cuando no hay novedades' do
    allow(puerto).to receive(:obtener_novedades).and_return([])
    expect(caso_de_uso.para).to include('Por el momento no tenemos novedades disponibles.')
  end

  it 'informa el error de la API' do
    allow(puerto).to receive(:obtener_novedades).and_raise(ApiError)
    expect(caso_de_uso.para).to eq(Mensajes.mensaje_novedades_error)
  end
end
