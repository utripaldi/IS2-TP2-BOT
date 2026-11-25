require 'spec_helper'
require 'faraday'
require_relative '../../app/adaptadores/adaptador_api'
require_relative '../../app/dominio/calificacion'
require_relative '../../app/dominio/contenido_lista'
require_relative '../../app/dominio/lista_contenidos'
require_relative '../../app/dominio/novedad'
require_relative '../../app/dominio/resultado_lista'
require_relative '../../app/dominio/usuario'

describe AdaptadorApi do
  let(:http_client) { instance_double(Faraday::Connection) }
  let(:adaptador) { described_class.new('http://fake-api:3000', http_client) }
  let(:contenido_lista) { ContenidoLista.new(email: 'juan@test.com', titulo: 'Inception') }
  let(:payload_lista) { { email: 'juan@test.com', titulo: 'Inception' }.to_json }
  let(:lista_api) do
    { peliculas: [{ titulo: 'Avatar', genero: 'Ciencia Ficcion', anio: 2009 }],
      series: [], miniseries: [] }
  end

  before(:each) do
    allow(http_client).to receive(:headers).and_return({})
  end

  def fake_response(status, body)
    Struct.new(:status, :body).new(status, body)
  end

  def respuesta_eliminacion
    fake_response(200, '{"codigo":"P1","titulo":"Inception","tipo":"pelicula","cantidad":7}')
  end

  it 'devuelve los datos del usuario si existe en la API' do
    allow(http_client).to receive(:get).with('usuarios', { chat_id: '123' })
                                       .and_return(fake_response(200, '[{"nombre": "Carlos"}]'))
    expect(adaptador.buscar_usuario_por_chat_id('123')).to have_attributes(nombre: 'Carlos')
  end

  it 'lanza ApiError si la API falla al buscar el usuario' do
    allow(http_client).to receive(:get).with('usuarios', { chat_id: '999' })
                                       .and_return(fake_response(404, '{"error": "No encontrado"}'))
    expect { adaptador.buscar_usuario_por_chat_id('999') }.to raise_error(ApiError)
  end

  it 'devuelve nil si la API no tiene usuario para el chat_id' do
    allow(http_client).to receive(:get).with('usuarios', { chat_id: '999' })
                                       .and_return(fake_response(200, '[]'))
    expect(adaptador.buscar_usuario_por_chat_id('999')).to be_nil
  end

  it 'registra un usuario exitosamente cuando la API responde 201' do
    allow(http_client).to receive(:post).and_return(fake_response(201, '{"id": 2, "nombre": "Ana"}'))
    usuario = Usuario.new(email: 'ana@mail.com', nombre: 'Ana', chat_id: '456')
    resultado = adaptador.registrar_usuario(usuario)
    expect(resultado).to be true
  end

  it 'devuelve error cuando la API rechaza el registro con 400' do
    allow(http_client).to receive(:post).and_return(fake_response(400, '{"error": "Email inválido"}'))
    usuario = Usuario.new(email: 'invalido', nombre: 'Ana', chat_id: '456')
    resultado = adaptador.registrar_usuario(usuario)
    expect(resultado).to be false
  end

  it 'devuelve error sin lanzar excepcion cuando la API responde con HTML' do
    allow(http_client).to receive(:post).and_return(fake_response(502, '<html>Bad Gateway</html>'))
    usuario = Usuario.new(email: 'ana@mail.com', nombre: 'Ana', chat_id: '456')
    resultado = adaptador.registrar_usuario(usuario)
    expect(resultado).to be false
  end

  it 'registra una calificacion exitosamente cuando la API responde 201' do
    allow(http_client).to receive(:post).with('calificaciones', anything, anything).and_return(fake_response(201, '{"descripcion":"Inception","puntaje":5}'))
    calificacion = Calificacion.new(chat_id: '123', codigo: 'P1', puntaje: 5)
    resultado = adaptador.registrar_calificacion(calificacion)
    expect(resultado.descripcion).to eq('Inception')
    expect(resultado.puntaje).to eq(5)
  end

  it 'devuelve error cuando la API rechaza la calificacion con 404' do
    allow(http_client).to receive(:post).with('calificaciones', anything, anything)
                                        .and_return(fake_response(404, '{"error": "No encontrado"}'))
    calificacion = Calificacion.new(chat_id: '999', codigo: 'P1', puntaje: 5)
    expect { adaptador.registrar_calificacion(calificacion) }.to raise_error(ApiError)
  end

  it 'obtiene sugerencias exitosamente cuando la API responde 200' do
    json = '[{"codigo":"MS1","titulo":"Chernobyl","tipo":"miniserie","likes":10}]'
    allow(http_client).to receive(:get).with('sugerencias', { email: 'juan@test.com' })
                                       .and_return(fake_response(200, json))

    sug = adaptador.obtener_sugerencias('juan@test.com')
    expect(sug.items.first.titulo).to eq('Chernobyl')
  end

  it 'devuelve error al obtener sugerencias si la API responde con error' do
    allow(http_client).to receive(:get).with('sugerencias', { email: 'juan@test.com' })
                                       .and_return(fake_response(404, '{"error":"Usuario inexistente"}'))

    expect(adaptador.obtener_sugerencias('juan@test.com')).to be_nil
  end

  it 'devuelve error sin lanzar excepcion si la conexion al pedir sugerencias falla' do
    allow(http_client).to receive(:get).with('sugerencias', { email: 'juan@test.com' })
                                       .and_raise(Faraday::ConnectionFailed.new('timeout'))

    expect(adaptador.obtener_sugerencias('juan@test.com')).to be_nil
  end

  it 'obtiene las novedades exitosamente cuando la API responde 200' do
    json = '[{"codigo":"P3","titulo":"Titanic","anio":1997,"tipo":"pelicula"}]'
    allow(http_client).to receive(:get).with('novedades').and_return(fake_response(200, json))

    resultado = adaptador.obtener_novedades

    expect(resultado.first).to have_attributes(titulo: 'Titanic', tipo: 'pelicula', anio: 1997)
  end

  it 'devuelve error al obtener novedades si la API responde con error' do
    allow(http_client).to receive(:get).with('novedades')
                                       .and_return(fake_response(500, '{"error":"Error interno"}'))

    expect { adaptador.obtener_novedades }.to raise_error(ApiError)
  end

  it 'devuelve error sin lanzar excepcion si la conexion al pedir novedades falla' do
    allow(http_client).to receive(:get).with('novedades')
                                       .and_raise(Faraday::ConnectionFailed.new('timeout'))

    expect { adaptador.obtener_novedades }.to raise_error(ApiError)
  end

  it 'agrega un contenido a la lista cuando la API responde 201' do
    allow(http_client).to receive(:post).with('lista', payload_lista, anything).and_return(fake_response(201, '{"codigo":"P1","titulo":"Inception","tipo":"pelicula","cantidad":1,"agregado":true}'))
    resultado = adaptador.agregar_a_lista(contenido_lista)
    expect(resultado).to have_attributes(cantidad: 1, agregado: true)
    expect(resultado.contenido).to have_attributes(titulo: 'Inception', tipo: 'pelicula')
  end

  it 'lanza el error de limite de la API al agregar a la lista' do
    allow(http_client).to receive(:post).and_return(fake_response(400, '{"error":"Lista llena","codigo_error":"lista_llena"}'))
    expect { adaptador.agregar_a_lista(contenido_lista) }.to raise_error(ListaLlenaError)
  end

  it 'lanza el error de contenido inexistente al agregar a la lista' do
    allow(http_client).to receive(:post).and_return(fake_response(404, '{"error":"Contenido inexistente","codigo_error":"contenido_inexistente"}'))
    expect { adaptador.agregar_a_lista(ContenidoLista.new(email: 'juan@test.com', titulo: 'Desconocido')) }.to raise_error(ContenidoInexistenteError)
  end

  it 'lanza error si falla la conexion al agregar a la lista' do
    allow(http_client).to receive(:post).and_raise(Faraday::ConnectionFailed.new('timeout'))
    expect { adaptador.agregar_a_lista(contenido_lista) }.to raise_error(ApiError)
  end

  it 'obtiene la lista del usuario cuando la API responde 200' do
    allow(http_client).to receive(:get).with('lista', { email: 'juan@test.com' }).and_return(fake_response(200, lista_api.to_json))
    resultado = adaptador.obtener_lista('juan@test.com')
    expect(resultado).to be_a(ListaContenidos)
    expect(resultado.peliculas.first).to have_attributes(titulo: 'Avatar', genero: 'Ciencia Ficcion', anio: 2009)
    expect(resultado.series).to be_empty
  end

  it 'lanza error de la API al obtener la lista' do
    allow(http_client).to receive(:get).and_return(fake_response(404, '{"error":"Usuario inexistente","codigo_error":"usuario_inexistente"}'))
    expect { adaptador.obtener_lista('inexistente@test.com') }.to raise_error(ApiError)
  end

  it 'lanza error si falla la conexion al obtener la lista' do
    allow(http_client).to receive(:get).and_raise(Faraday::ConnectionFailed.new('timeout'))
    expect { adaptador.obtener_lista('juan@test.com') }.to raise_error(ApiError)
  end

  it 'elimina un contenido de la lista cuando la API responde 200' do
    allow(http_client).to receive(:run_request)
      .with(:delete, 'lista', payload_lista, { 'Content-Type' => 'application/json' }).and_return(respuesta_eliminacion)
    resultado = adaptador.eliminar_de_lista(contenido_lista)
    expect(resultado).to have_attributes(cantidad: 7)
    expect(resultado.contenido).to have_attributes(titulo: 'Inception', tipo: 'pelicula')
  end

  it 'lanza error si el contenido no estaba en la lista' do
    allow(http_client).to receive(:run_request)
      .and_return(fake_response(404, '{"error":"No estaba","codigo_error":"contenido_no_en_lista"}'))
    expect { adaptador.eliminar_de_lista(contenido_lista) }.to raise_error(ContenidoNoEnListaError)
  end

  it 'lanza error si falla la conexion al eliminar de la lista' do
    allow(http_client).to receive(:run_request)
      .and_raise(Faraday::ConnectionFailed.new('timeout'))

    expect { adaptador.eliminar_de_lista(contenido_lista) }.to raise_error(ApiError)
  end

  it 'obtiene los likes del usuario cuando la API responde 200' do
    allow(http_client).to receive(:get).with('likes', { email: 'juan@test.com' }).and_return(fake_response(200, lista_api.to_json))
    resultado = adaptador.obtener_likes('juan@test.com')
    expect(resultado).to be_a(ListaContenidos)
    expect(resultado.peliculas.first).to have_attributes(titulo: 'Avatar', genero: 'Ciencia Ficcion', anio: 2009)
  end

  it 'lanza error de la API al obtener los likes' do
    allow(http_client).to receive(:get)
      .and_return(fake_response(404, '{"error":"Usuario inexistente"}'))

    expect { adaptador.obtener_likes('inexistente@test.com') }.to raise_error(ApiError)
  end
end
