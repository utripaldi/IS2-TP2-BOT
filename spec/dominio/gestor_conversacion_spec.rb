require 'spec_helper'
require_relative '../../app/dominio/gestor_conversacion'
require_relative '../../app/adaptadores/adaptador_ia_mock'
require_relative '../../app/adaptadores/adaptador_api_mock'
require_relative '../../app/dominio/contenido_lista'
require_relative '../../app/dominio/lista_contenidos'
require_relative '../../app/dominio/resultado_lista'
require_relative '../../app/dominio/usuario'
require_relative '../../app/presentadores/presentador_sugerencias'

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

  def configurar_calificacion(descripcion)
    api_mock.descripcion_calificacion = descripcion
  end

  def resultado_lista(agregado:, cantidad:)
    ResultadoLista.new(
      contenido: ContenidoLista.new(titulo: 'Parasite', tipo: 'pelicula'),
      cantidad: cantidad,
      agregado: agregado
    )
  end

  def lista_completa
    ListaContenidos.new(
      peliculas: [
        ContenidoLista.new(titulo: 'El Padrino', genero: 'Crimen', anio: 1972),
        ContenidoLista.new(titulo: 'Interstellar', genero: 'Ciencia ficción', anio: 2014),
        ContenidoLista.new(titulo: 'Parasite', genero: 'Drama', anio: 2019)
      ],
      series: [
        ContenidoLista.new(titulo: 'Breaking Bad', genero: 'Crimen', anio: 2008),
        ContenidoLista.new(titulo: 'The Last of Us', genero: 'Drama', anio: 2023)
      ],
      miniseries: [
        ContenidoLista.new(titulo: 'Chernobyl', genero: 'Drama', anio: 2019),
        ContenidoLista.new(titulo: "The Queen's Gambit", genero: 'Drama', anio: 2020)
      ]
    )
  end

  def configurar_sugerencia_detallada(api, adaptador_ia)
    api.sugerencias_mock = [{ codigo: 'P1', titulo: 'Parasite', genero: 'Drama', anio: 2019,
                              tipo: 'pelicula', director: 'Bong Joon Ho', actores: 'Song Kang-ho',
                              sinopsis: 'A poor family...' }]
    adaptador_ia.traduccion_mock = 'Una familia pobre se infiltra...'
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
    expect(respuesta).to eq(Mensajes.mensaje_error)
  end

  it 'responde con mensaje de error si la API falla al buscar usuario' do
    allow(api_mock).to receive(:buscar_usuario_por_chat_id).and_raise(ApiError)
    respuesta = manager.procesar_mensaje(chat_id, user_name, 'Hola')
    expect(respuesta).to eq(Mensajes.mensaje_error)
  end

  context 'when el usuario ya esta registrado' do
    before(:each) do
      api_mock.registrar_usuario(
        Usuario.new(email: 'pepito@mail.com', nombre: 'Pepito',
                    chat_id: chat_id, username: user_name)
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

    it 'devuelve sugerencia detallada cuando la API retorna datos enriquecidos' do
      configurar_sugerencia_detallada(api_mock, ia_mock)
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero sugerencias')
      expect(respuesta).to include("🎲 Sugerencia detallada\n────────────────────────", 'Una familia pobre se infiltra...')
    end

    it 'informa un mensaje generico sin encabezado cuando no hay sugerencias disponibles' do
      api_mock.sugerencias_mock = []
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero sugerencias')

      expect(respuesta).to eq(PresentadorSugerencias::MENSAJE_SIN_SUGERENCIAS)
      expect(respuesta).not_to include('Sugerencias por likes', 'Sugerencias para hoy')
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

    it 'agrega un contenido a la lista del usuario registrado' do
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero agregar Inception a mi lista')
      expect(respuesta).to eq(MensajesLista.contenido_agregado('Inception', 'pelicula', 1))
      expect(api_mock.agregados_a_lista.last).to have_attributes(email: 'pepito@mail.com', titulo: 'Inception')
    end

    it 'informa cuando el contenido ya estaba en la lista' do
      api_mock.resultado_lista_mock = resultado_lista(agregado: false, cantidad: 8)
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero agregar Parasite a mi lista')
      expect(respuesta).to eq(MensajesLista.contenido_duplicado('Parasite', 'pelicula', 8))
    end

    it 'informa cuando la lista esta llena' do
      allow(api_mock).to receive(:agregar_a_lista).and_raise(ListaLlenaError)
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero agregar Parasite a mi lista')
      expect(respuesta).to eq(MensajesLista.lista_llena)
    end

    it 'informa cuando el contenido no existe' do
      allow(api_mock).to receive(:agregar_a_lista).and_raise(ContenidoInexistenteError)
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero agregar Desconocida a mi lista')
      expect(respuesta).to eq(MensajesLista.contenido_inexistente)
    end

    it 'solicita el titulo en el mismo mensaje cuando no fue indicado' do
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero agregar a mi lista')
      expect(respuesta).to eq(MensajesLista.titulo_requerido)
      expect(api_mock.agregados_a_lista).to be_empty
    end

    it 'informa un error si no se pudo agregar el contenido a la lista' do
      api_mock.debe_fallar = true
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero sumar Inception a mi lista')
      expect(respuesta).to eq(MensajesLista.error_al_agregar)
    end

    it 'muestra los contenidos de la lista agrupados por tipo' do
      api_mock.lista_mock = lista_completa
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero ver mi lista')
      expect(respuesta).to include('🎥 Películas', '📺 Series', '🎬 Miniseries')
      expect(respuesta).to include('• El Padrino · Crimen · 1972', '📂 Tenés 7 de 20 contenidos guardados.')
    end

    it 'informa cuando la lista no tiene contenidos' do
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero ver mi lista')
      expect(respuesta).to eq(MensajesLista.lista_vacia)
    end

    it 'informa un error si no se pudo obtener la lista' do
      api_mock.debe_fallar = true
      respuesta = manager.procesar_mensaje(chat_id, user_name, 'Quiero ver mi lista')
      expect(respuesta).to eq(MensajesLista.error_al_obtener)
    end
  end

  describe 'calificar' do
    it 'registra la calificacion del contenido y confirma al usuario' do
      respuesta = manager.calificar(chat_id, 'P1', 5)

      expect(respuesta).to eq(Mensajes.mensaje_calificacion_registrada('Inception', 5))
      expect(api_mock.calificaciones.last).to have_attributes(
        chat_id: chat_id, codigo: 'P1', puntaje: 5
      )
    end

    it 'incluye el capitulo en la confirmacion si es una miniserie' do
      configurar_calificacion('el capítulo 2 de Stranger Things')

      respuesta = manager.calificar(chat_id, 'EP2', 4)

      expect(respuesta).to eq(Mensajes.mensaje_calificacion_registrada('el capítulo 2 de Stranger Things', 4))
    end

    it 'incluye el capitulo y la temporada en la confirmacion si es una serie' do
      configurar_calificacion('el capítulo 3 de la temporada 1 de Friends')

      respuesta = manager.calificar(chat_id, 'EP3', 5)

      expect(respuesta).to eq(Mensajes.mensaje_calificacion_registrada('el capítulo 3 de la temporada 1 de Friends', 5))
    end

    it 'informa un error generico si no se pudo registrar la calificacion' do
      api_mock.debe_fallar = true

      respuesta = manager.calificar(chat_id, 'P1', 5)

      expect(respuesta).to eq(Mensajes.mensaje_calificacion_error)
    end
  end
end
