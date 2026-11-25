require 'spec_helper'
require_relative '../../app/dominio/consulta_likes'
require_relative '../../app/dominio/errores'
require_relative '../../app/dominio/lista_contenidos'
require_relative '../../app/dominio/usuario'
require_relative '../../app/puertos/puerto_api'

describe ConsultaLikes do
  let(:puerto) { instance_double(PuertoApi) }
  let(:consulta) { described_class.new(puerto) }
  let(:usuario) { Usuario.new(nombre: 'Juan', email: 'juan@mail.com', chat_id: '1') }

  it 'obtiene los likes del usuario mediante su email' do
    likes = ListaContenidos.new
    allow(puerto).to receive(:obtener_likes).with(usuario.email).and_return(likes)
    expect(consulta.para(usuario)).to eq(likes)
  end

  it 'propaga el error de la API' do
    allow(puerto).to receive(:obtener_likes).and_raise(ApiError)
    expect { consulta.para(usuario) }.to raise_error(ApiError)
  end
end
