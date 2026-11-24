require 'spec_helper'
require_relative '../../app/dominio/resultado_registro'

describe ResultadoRegistro do
  it 'almacena el estado y los datos opcionales' do
    resultado = described_class.new(estado: :usuario_creado, nombre: 'Carlos', email: 'carlos@mail.com')

    expect(resultado.estado).to eq(:usuario_creado)
    expect(resultado.nombre).to eq('Carlos')
    expect(resultado.email).to eq('carlos@mail.com')
  end
end
