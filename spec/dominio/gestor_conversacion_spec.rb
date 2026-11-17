require 'spec_helper'
require_relative '../../app/dominio/gestor_conversacion'
require_relative '../../app/adaptadores/adaptador_ia_mock'
require_relative '../../app/adaptadores/adaptador_api_mock'

describe GestorConversacion do
  let(:ia_mock) { AdaptadorIAMock.new }
  let(:api_mock) { AdaptadorApiMock.new }
  let(:manager) { described_class.new(ia_mock, api_mock) }
  let(:chat_id) { '123456' }
  let(:user_name) { 'carlos_tg' }

  def iniciar_flujo_hasta_nombre
    manager.procesar_mensaje(chat_id, user_name, 'Hola')
    manager.procesar_mensaje(chat_id, user_name, 'Pepito')
  end

  def configurar_calificacion(titulo, tipo, capitulo = nil, temporada = nil)
    api_mock.titulo_calificacion = titulo
    api_mock.tipo_calificacion = tipo
    api_mock.capitulo_calificacion = capitulo
    api_mock.temporada_calificacion = temporada
  end

  it 'inicia la conversacion pidiendo el nombre a un usuario no registrado' do
    respuesta = manager.procesar_mensaje(chat_id, user_name, 'Hola')
    expect(respuesta).to include('¡Bienvenido al bot de Netflix! 🍿✨')
  end

  it 'solicita el mail luego de recibir el nombre' do
    manager.procesar_mensaje(chat_id, user_name, 'Hola')
    respuesta = manager.procesar_mensaje(chat_id, user_name, 'Pepito')
    expect(respuesta).to include('Muy bien, Pepito! 🎬')
  end

  it 'confirma el registro exitoso cuando se proporciona un mail valido' do
    iniciar_flujo_hasta_nombre
    respuesta = manager.procesar_mensaje(chat_id, user_name, 'pepito@mail.com')
    expect(respuesta).to include('Pepito, tu usuario asociado al mail pepito@mail.com fue creado con exito')
  end

  it 'registra directamente en un solo mensaje si la IA extrae nombre y mail' do
    texto = 'Hola me llamo Ana y mi mail es ana@netflix.com'
    respuesta = manager.procesar_mensaje(chat_id, user_name, texto)
    expect(respuesta).to include('Ana, tu usuario asociado al mail ana@netflix.com fue creado con exito')
  end

  it 'responde con mensaje de error si la IA falla' do
    ia_mock.siguiente_respuesta = InterpretacionIA.new(:error)
    respuesta = manager.procesar_mensaje(chat_id, user_name, 'Hola')
    expect(respuesta).to eq(Mensajes.mensaje_error_ia)
  end

  context 'when el usuario ya esta registrado' do
    before(:each) do
      api_mock.registrar_usuario(
        email: 'pepito@mail.com', nombre: 'Pepito',
        chat_id: chat_id, username: user_name
      )
    end

    it 'saluda cordialmente si el usuario ya se encuentra registrado' do
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Hola')
      expect(respuesta).to include('¡Hola de nuevo, Pepito! 🍿')
    end

    it 'devuelve sugerencias de likes cuando el usuario registrado las solicita' do
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero sugerencias')
      expect(respuesta).to include('💡 Sugerencias por likes')
      expect(respuesta).to include('🥇 🎬 Chernobyl - 👍 1.250')
      expect(respuesta).to include('🥈 📽️ Inception - 👍 2')
    end

    it 'devuelve sugerencias de clima cuando la API retorna pronostico de lluvia' do
      api_mock.sugerencias_mock = [{ codigo: 'P1', titulo: 'Inception', tipo: 'pelicula', clima: 'lluvia_hoy' }]
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero sugerencias')
      expect(respuesta).to include('🌧️ Sugerencias para hoy', '☔ Día de lluvia: ideal para quedarse en casa', '🎥 Inception')
    end

    it 'devuelve sugerencias de clima cuando la API retorna pronostico despejado' do
      api_mock.sugerencias_mock = [{ codigo: 'P1', titulo: 'The Matrix', tipo: 'pelicula', clima: 'despejado' }]
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero sugerencias')
      expect(respuesta).to include('☀️ Sugerencias para hoy', '🌤️ Día despejado: una peli y a disfrutar el resto del día', '🎥 The Matrix')
    end

    it 'informa mensaje amigable cuando no hay sugerencias disponibles' do
      api_mock.sugerencias_mock = []
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero sugerencias')
      expect(respuesta).to include('Por el momento no tenemos sugerencias disponibles para vos.')
    end

    it 'informa error si falla la llamada a sugerencias de la API' do
      api_mock.debe_fallar = true
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero sugerencias')
      expect(respuesta).to eq(Mensajes.mensaje_sugerencias_error)
    end

    it 'devuelve novedades cuando el usuario registrado las solicita' do
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero ver novedades')
      expect(respuesta).to include('🔔 🆕 Últimas novedades')
      expect(respuesta).to include('📽️ Titanic (1997)')
    end

    it 'informa un mensaje amigable cuando no hay novedades disponibles' do
      api_mock.novedades_mock = []
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero ver novedades')
      expect(respuesta).to include('Por el momento no tenemos novedades disponibles.')
    end

    it 'informa un error si falla la llamada de novedades a la API' do
      api_mock.debe_fallar = true
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero ver novedades')
      expect(respuesta).to eq(Mensajes.mensaje_novedades_error)
    end
  end

  describe 'calificar' do
    it 'registra la calificacion del contenido y confirma al usuario' do
      respuesta = manager.calificar(chat_id, 'P1', 5)

      expect(respuesta).to eq(Mensajes.mensaje_calificacion_registrada('Inception', 5))
      expect(api_mock.calificaciones.last).to include(
        chat_id: chat_id, codigo: 'P1', puntaje: 5
      )
    end

    it 'incluye el capitulo en la confirmacion si es una miniserie' do
      configurar_calificacion('Stranger Things', 'miniserie', 2)

      respuesta = manager.calificar(chat_id, 'EP2', 4)

      expect(respuesta).to eq(Mensajes.mensaje_calificacion_registrada('Stranger Things', 4, tipo: 'miniserie', capitulo: 2))
    end

    it 'incluye el capitulo y la temporada en la confirmacion si es una serie' do
      configurar_calificacion('Friends', 'serie', 3, 1)

      respuesta = manager.calificar(chat_id, 'EP3', 5)

      expect(respuesta).to eq(Mensajes.mensaje_calificacion_registrada('Friends', 5, tipo: 'serie', capitulo: 3, temporada: 1))
    end

    it 'informa un error generico si no se pudo registrar la calificacion' do
      api_mock.debe_fallar = true

      respuesta = manager.calificar(chat_id, 'P1', 5)

      expect(respuesta).to eq(Mensajes.mensaje_calificacion_error)
    end
  end
end
