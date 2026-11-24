require 'spec_helper'
require_relative '../../app/dominio/resultado_registro'
require_relative '../../app/presentadores/presentador_registro'

describe PresentadorRegistro do
  it 'formatea mensaje de bienvenida' do
    expect(described_class.bienvenida).to eq(
      '¡Bienvenido al bot de Netflix! 🍿✨ Vemos que no estás registrado ¿Cuál es tu nombre? 😊'
    )
  end

  it 'formatea pedido de email' do
    expect(described_class.pedir_email('Carlos')).to eq(
      'Muy bien, Carlos! 🎬 Para finalizar ¿Cuál es tu mail? 📧'
    )
  end

  it 'formatea confirmacion de usuario creado' do
    expect(described_class.usuario_creado('Carlos', 'Carlos@netflix.com')).to eq(
      'Carlos, tu usuario asociado al mail Carlos@netflix.com fue creado con exito ¿Que deseas hacer ahora?'
    )
  end

  it 'formatea mensaje de email invalido' do
    expect(described_class.email_invalido).to eq(
      '❌ Ese mail no es válido. Intentá de nuevo. 📧'
    )
  end

  it 'formatea mensaje de usuario ya registrado' do
    expect(described_class.usuario_ya_registrado('Carlos')).to eq(
      '¡Ya estás registrado como Carlos! 🍿 ¿En qué puedo ayudarte?'
    )
  end

  it 'renderiza resultado de bienvenida' do
    resultado = ResultadoRegistro.new(estado: :bienvenida)
    expect(described_class.render(resultado)).to eq(described_class.bienvenida)
  end

  it 'renderiza resultado de pedir email' do
    resultado = ResultadoRegistro.new(estado: :pedir_email, nombre: 'Carlos')
    expect(described_class.render(resultado)).to eq(described_class.pedir_email('Carlos'))
  end
end
