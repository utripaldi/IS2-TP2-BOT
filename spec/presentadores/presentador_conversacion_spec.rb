require 'spec_helper'
require_relative '../../app/presentadores/presentador_conversacion'

describe PresentadorConversacion do
  it 'formatea el saludo para un usuario registrado' do
    expect(described_class.saludo_registrado('Carlos')).to eq(
      '¡Hola de nuevo, Carlos! 🍿 ¿Qué deseas ver hoy?'
    )
  end

  it 'devuelve el mensaje de error general' do
    expect(described_class.error).to eq(
      '¡Ups! Hubo un error, por favor volvé a intentarlo más tarde.'
    )
  end

  it 'devuelve el mensaje para comandos desconocidos' do
    expect(described_class.comando_desconocido).to eq(
      'Uh? No te entiendo! Me repetis la pregunta?'
    )
  end
end
