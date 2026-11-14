require 'spec_helper'
require 'faraday'
require_relative '../../app/adaptadores/adaptador_api'

describe AdaptadorApi do
  let(:http_client) { instance_double(Faraday::Connection) }
  let(:adaptador) { described_class.new('http://fake-api:3000', http_client) }

  def fake_response(status, body)
    Struct.new(:status, :body).new(status, body)
  end

  it 'devuelve los datos del usuario si existe en la API' do
    allow(http_client).to receive(:get).with('usuarios', { chat_id: '123' })
                                       .and_return(fake_response(200, '[{"id": 1, "nombre": "Carlos"}]'))
    expect(adaptador.buscar_usuario_por_chat_id('123')).to eq({ id: 1, nombre: 'Carlos' })
  end

  it 'devuelve nil si el usuario no existe en la API' do
    allow(http_client).to receive(:get).with('usuarios', { chat_id: '999' })
                                       .and_return(fake_response(404, '{"error": "No encontrado"}'))
    expect(adaptador.buscar_usuario_por_chat_id('999')).to be_nil
  end

  it 'registra un usuario exitosamente cuando la API responde 201' do
    allow(http_client).to receive(:post).and_return(fake_response(201, '{"id": 2, "nombre": "Ana"}'))
    datos = { email: 'ana@mail.com', nombre: 'Ana', chat_id: '456' }
    resultado = adaptador.registrar_usuario(datos)
    expect(resultado[:ok]).to be true
  end

  it 'devuelve error cuando la API rechaza el registro con 400' do
    allow(http_client).to receive(:post).and_return(fake_response(400, '{"error": "Email inválido"}'))
    datos = { email: 'invalido', nombre: 'Ana', chat_id: '456' }
    resultado = adaptador.registrar_usuario(datos)
    expect(resultado[:ok]).to be false
  end

  it 'devuelve error sin lanzar excepcion cuando la API responde con HTML' do
    allow(http_client).to receive(:post).and_return(fake_response(502, '<html>Bad Gateway</html>'))
    datos = { email: 'ana@mail.com', nombre: 'Ana', chat_id: '456' }
    resultado = adaptador.registrar_usuario(datos)
    expect(resultado[:ok]).to be false
  end

  it 'registra una calificacion exitosamente cuando la API responde 201' do
    allow(http_client).to receive(:post).with('calificaciones', anything, anything).and_return(fake_response(201, '{"titulo":"Inception","puntaje":5}'))
    datos = { chat_id: '123', codigo: 'P1', puntaje: 5 }
    resultado = adaptador.registrar_calificacion(datos)
    expect(resultado[:ok]).to be true
    expect(resultado[:titulo]).to eq('Inception')
  end

  it 'devuelve error cuando la API rechaza la calificacion con 404' do
    allow(http_client).to receive(:post).with('calificaciones', anything, anything)
                                        .and_return(fake_response(404, '{"error": "No encontrado"}'))
    datos = { chat_id: '999', codigo: 'P1', puntaje: 5 }
    resultado = adaptador.registrar_calificacion(datos)
    expect(resultado[:ok]).to be false
  end

  it 'marca la calificacion como duplicada cuando la API responde 409' do
    allow(http_client).to receive(:post).with('calificaciones', anything, anything).and_return(fake_response(409, '{"error":"Ya calificaste este contenido","titulo":"Inception"}'))
    datos = { chat_id: '123', codigo: 'P1', puntaje: 5 }
    resultado = adaptador.registrar_calificacion(datos)
    expect(resultado[:duplicada]).to be true
    expect(resultado[:titulo]).to eq('Inception')
  end
end
