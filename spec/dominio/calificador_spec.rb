require 'spec_helper'
require_relative '../../app/adaptadores/adaptador_api_mock'
require_relative '../../app/dominio/calificador'
require_relative '../../app/dominio/errores'

describe Calificador do
  let(:api_mock) { AdaptadorApiMock.new }
  let(:calificador) { described_class.new(api_mock) }
  let(:chat_id) { '123456' }

  it 'registra la calificacion y devuelve el objeto Calificacion' do
    resultado = calificador.calificar(chat_id, 'P1', 5)

    expect(resultado).to have_attributes(descripcion: 'Inception', puntaje: 5)
    expect(api_mock.calificaciones.last).to have_attributes(chat_id: chat_id, codigo: 'P1', puntaje: 5)
  end

  it 'devuelve la descripcion con capitulo si es una miniserie' do
    api_mock.descripcion_calificacion = 'el capítulo 2 de Stranger Things'

    resultado = calificador.calificar(chat_id, 'EP2', 4)
    expect(resultado.descripcion).to eq('el capítulo 2 de Stranger Things')
  end

  it 'devuelve la descripcion con capitulo y temporada si es una serie' do
    api_mock.descripcion_calificacion = 'el capítulo 3 de la temporada 1 de Friends'

    resultado = calificador.calificar(chat_id, 'EP3', 5)
    expect(resultado.descripcion).to eq('el capítulo 3 de la temporada 1 de Friends')
  end

  it 'lanza ApiError si falla el registro en la API' do
    api_mock.debe_fallar = true

    expect { calificador.calificar(chat_id, 'P1', 5) }.to raise_error(ApiError)
  end
end
