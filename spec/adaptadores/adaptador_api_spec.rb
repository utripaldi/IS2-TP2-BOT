require 'spec_helper'
require 'faraday'
require_relative '../../app/adaptadores/adaptador_api'

describe AdaptadorApi do
  let(:http_client) { instance_double(Faraday::Connection) }
  let(:adaptador) { described_class.new('http://fake-api:3000', http_client) }
  let(:datos_lista) { { email: 'juan@test.com', titulo: 'Inception' } }
  let(:payload_lista) { datos_lista.to_json }

  before(:each) do
    allow(http_client).to receive(:headers).and_return({})
  end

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
    allow(http_client).to receive(:post).with('calificaciones', anything, anything).and_return(fake_response(201, '{"descripcion":"Inception","puntaje":5}'))
    datos = { chat_id: '123', codigo: 'P1', puntaje: 5 }
    resultado = adaptador.registrar_calificacion(datos)
    expect(resultado[:ok]).to be true
    expect(resultado[:descripcion]).to eq('Inception')
  end

  it 'devuelve error cuando la API rechaza la calificacion con 404' do
    allow(http_client).to receive(:post).with('calificaciones', anything, anything)
                                        .and_return(fake_response(404, '{"error": "No encontrado"}'))
    datos = { chat_id: '999', codigo: 'P1', puntaje: 5 }
    resultado = adaptador.registrar_calificacion(datos)
    expect(resultado[:ok]).to be false
  end

  it 'obtiene sugerencias exitosamente cuando la API responde 200' do
    json = '[{"codigo":"MS1","titulo":"Chernobyl","tipo":"miniserie","likes":10}]'
    allow(http_client).to receive(:get).with('sugerencias', { email: 'juan@test.com' })
                                       .and_return(fake_response(200, json))

    expect(adaptador.obtener_sugerencias('juan@test.com')[:sugerencias].first[:titulo]).to eq('Chernobyl')
  end

  it 'devuelve error al obtener sugerencias si la API responde con error' do
    allow(http_client).to receive(:get).with('sugerencias', { email: 'juan@test.com' })
                                       .and_return(fake_response(404, '{"error":"Usuario inexistente"}'))

    resultado = adaptador.obtener_sugerencias('juan@test.com')
    expect(resultado[:ok]).to be false
  end

  it 'devuelve error sin lanzar excepcion si la conexion al pedir sugerencias falla' do
    allow(http_client).to receive(:get).with('sugerencias', { email: 'juan@test.com' })
                                       .and_raise(Faraday::ConnectionFailed.new('timeout'))

    expect(adaptador.obtener_sugerencias('juan@test.com')[:ok]).to be false
  end

  it 'obtiene las novedades exitosamente cuando la API responde 200' do
    json = '[{"codigo":"P3","titulo":"Titanic","anio":1997,"tipo":"pelicula"}]'
    allow(http_client).to receive(:get).with('novedades').and_return(fake_response(200, json))

    resultado = adaptador.obtener_novedades

    expect(resultado[:ok]).to be true
    expect(resultado[:novedades].first).to include(titulo: 'Titanic', tipo: 'pelicula')
  end

  it 'devuelve error al obtener novedades si la API responde con error' do
    allow(http_client).to receive(:get).with('novedades')
                                       .and_return(fake_response(500, '{"error":"Error interno"}'))

    resultado = adaptador.obtener_novedades

    expect(resultado[:ok]).to be false
  end

  it 'devuelve error sin lanzar excepcion si la conexion al pedir novedades falla' do
    allow(http_client).to receive(:get).with('novedades')
                                       .and_raise(Faraday::ConnectionFailed.new('timeout'))

    expect(adaptador.obtener_novedades[:ok]).to be false
  end

  it 'agrega un contenido a la lista cuando la API responde 201' do
    allow(http_client).to receive(:post).with('lista', payload_lista, anything).and_return(fake_response(201, '{"codigo":"P1","titulo":"Inception","tipo":"pelicula","cantidad":1}'))
    resultado = adaptador.agregar_a_lista(datos_lista)
    expect(resultado[:ok]).to be true
    expect(resultado[:contenido]).to include(titulo: 'Inception', tipo: 'pelicula')
    expect(resultado[:cantidad]).to eq(1)
  end

  it 'devuelve el error de limite de la API al agregar a la lista' do
    allow(http_client).to receive(:post).and_return(fake_response(400, '{"error":"Se alcanzó el límite máximo de 20 contenidos en la lista"}'))
    resultado = adaptador.agregar_a_lista(datos_lista)
    expect(resultado[:ok]).to be false
    expect(resultado[:error]).to include('límite máximo')
  end

  it 'devuelve el error de contenido inexistente al agregar a la lista' do
    allow(http_client).to receive(:post).and_return(fake_response(404, '{"error":"Contenido inexistente en el catálogo"}'))
    resultado = adaptador.agregar_a_lista(email: 'juan@test.com', titulo: 'Desconocido')
    expect(resultado[:ok]).to be false
    expect(resultado[:error]).to include('Contenido inexistente')
  end

  it 'devuelve error si falla la conexion al agregar a la lista' do
    allow(http_client).to receive(:post).and_raise(Faraday::ConnectionFailed.new('timeout'))
    resultado = adaptador.agregar_a_lista(datos_lista)
    expect(resultado[:ok]).to be false
  end
end
