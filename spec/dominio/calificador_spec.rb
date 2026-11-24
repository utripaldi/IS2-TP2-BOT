require 'spec_helper'
require_relative '../../app/adaptadores/adaptador_api_mock'
require_relative '../../app/dominio/calificador'

describe Calificador do
  let(:api_mock) { AdaptadorApiMock.new }
  let(:calificador) { described_class.new(api_mock) }
  let(:chat_id) { '123456' }

  it 'registra la calificacion del contenido y confirma al usuario' do
    respuesta = calificador.calificar(chat_id, 'P1', 5)

    expect(respuesta).to eq(Mensajes.mensaje_calificacion_registrada('Inception', 5))
    expect(api_mock.calificaciones.last).to have_attributes(
      chat_id: chat_id, codigo: 'P1', puntaje: 5
    )
  end

  it 'incluye el capitulo en la confirmacion si es una miniserie' do
    api_mock.descripcion_calificacion = 'el capítulo 2 de Stranger Things'

    expect(calificador.calificar(chat_id, 'EP2', 4)).to eq(
      Mensajes.mensaje_calificacion_registrada('el capítulo 2 de Stranger Things', 4)
    )
  end

  it 'incluye el capitulo y la temporada en la confirmacion si es una serie' do
    api_mock.descripcion_calificacion = 'el capítulo 3 de la temporada 1 de Friends'

    expect(calificador.calificar(chat_id, 'EP3', 5)).to eq(
      Mensajes.mensaje_calificacion_registrada('el capítulo 3 de la temporada 1 de Friends', 5)
    )
  end

  it 'informa un error generico si no se pudo registrar la calificacion' do
    api_mock.debe_fallar = true

    expect(calificador.calificar(chat_id, 'P1', 5)).to eq(Mensajes.mensaje_calificacion_error)
  end
end
