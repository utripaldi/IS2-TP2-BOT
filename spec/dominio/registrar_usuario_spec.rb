require 'spec_helper'
require_relative '../../app/dominio/interpretacion_ia'
require_relative '../../app/dominio/registrar_usuario'
require_relative '../../app/dominio/sesion'
require_relative '../../app/dominio/usuario'
require_relative '../../app/puertos/puerto_api'

describe RegistrarUsuario do
  let(:puerto) { instance_double(PuertoApi) }
  let(:registrar) { described_class.new(puerto) }
  let(:sesion) { Sesion.new }
  let(:chat_id) { '1' }
  let(:interpretacion_completa) { InterpretacionIA.new(:registrarse, nombre: 'Ana', email: 'ana@mail.com') }

  it 'pide el nombre cuando la sesion esta vacia' do
    expect(registrar.mensaje_para(sesion, chat_id, InterpretacionIA.new(:saludo), '')).to eq(Mensajes.mensaje_bienvenida)
  end

  it 'pide el email cuando solo se conoce el nombre' do
    interpretacion = InterpretacionIA.new(:dar_nombre, nombre: 'Ana')
    expect(registrar.mensaje_para(sesion, chat_id, interpretacion, '')).to eq(Mensajes.mensaje_pedir_email('Ana'))
  end

  it 'registra al usuario cuando la sesion esta completa' do
    allow(puerto).to receive(:registrar_usuario) do |usuario_registrado|
      expect(usuario_registrado).to have_attributes(nombre: 'Ana', email: 'ana@mail.com', chat_id: chat_id)
      true
    end
    expect(registrar.mensaje_para(sesion, chat_id, interpretacion_completa, '')).to eq(Mensajes.mensaje_usuario_creado('Ana', 'ana@mail.com'))
  end

  it 'descarta el email rechazado por la API' do
    interpretacion = InterpretacionIA.new(:registrarse, nombre: 'Ana', email: 'invalido')
    allow(puerto).to receive(:registrar_usuario).and_return(false)
    expect(registrar.mensaje_para(sesion, chat_id, interpretacion, '')).to eq(Mensajes.mensaje_email_invalido)
    expect(sesion.email).to be_nil
  end
end
