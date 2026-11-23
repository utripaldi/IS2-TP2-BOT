require 'spec_helper'
require_relative '../../app/adaptadores/adaptador_ia_mock'

describe AdaptadorIAMock do
  subject(:adaptador) { described_class.new }

  let(:respuesta_con_entidades) do
    { intencion: 'registrarse', datos: { nombre: 'Ana', email: 'ana@netflix.com' } }
  end

  it 'construye interpretaciones con campos explícitos' do
    adaptador.siguiente_respuesta = respuesta_con_entidades
    resultado = adaptador.interpretar('hola')
    expect(resultado).to have_attributes(intencion: :registrarse, nombre: 'Ana', email: 'ana@netflix.com')
    expect(resultado).not_to respond_to(:datos)
  end

  it 'normaliza una intencion desconocida a :desconocido' do
    adaptador.siguiente_respuesta = { intencion: :inventada }
    expect(adaptador.interpretar('hola').intencion).to eq(:desconocido)
  end

  it 'acepta entidades directas en la respuesta configurada' do
    adaptador.siguiente_respuesta = { intencion: :agregar_a_lista, titulo: 'Inception' }
    expect(adaptador.interpretar('hola').titulo).to eq('Inception')
  end
end
