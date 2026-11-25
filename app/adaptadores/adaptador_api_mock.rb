require_relative '../puertos/puerto_api'
require_relative '../dominio/calificacion'
require_relative '../dominio/contenido_lista'
require_relative '../dominio/errores'
require_relative '../dominio/lista_contenidos'
require_relative '../dominio/novedad'
require_relative '../dominio/resultado_lista'
require_relative '../dominio/usuario'
require_relative './mapeador_sugerencias_api'

class AdaptadorApiMock < PuertoApi
  EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i

  attr_accessor :debe_fallar, :descripcion_calificacion, :sugerencias_mock,
                :novedades_mock, :resultado_lista_mock, :lista_mock, :likes_mock
  attr_reader :calificaciones, :agregados_a_lista, :eliminados_de_lista

  def initialize
    super()
    @usuarios = {}
    @calificaciones = []
    @agregados_a_lista = []
    @eliminados_de_lista = []
    @debe_fallar = false
    @resultado_lista_mock = nil
    @lista_mock = ListaContenidos.new
    @likes_mock = ListaContenidos.new
    @descripcion_calificacion = 'Inception'
    @sugerencias_mock = [
      { codigo: 'MS1', titulo: 'Chernobyl', tipo: 'miniserie', likes: 1250 },
      { codigo: 'P1', titulo: 'Inception', tipo: 'pelicula', likes: 2 }
    ]
    @novedades_mock = [
      Novedad.new(codigo: 'P2', titulo: 'Titanic', tipo: 'pelicula', anio: 1997),
      Novedad.new(codigo: 'MS2', titulo: 'The Queen\'s Gambit', tipo: 'miniserie', anio: 2020)
    ]
  end

  def buscar_usuario_por_chat_id(chat_id)
    @usuarios[chat_id.to_s]
  end

  def registrar_usuario(usuario)
    return false if @debe_fallar
    return false unless usuario.email =~ EMAIL_REGEX

    chat_id = usuario.chat_id.to_s
    @usuarios[chat_id] = Usuario.new(
      nombre: usuario.nombre,
      email: usuario.email,
      chat_id: chat_id,
      username: usuario.username
    )
    true
  end

  def registrar_calificacion(calificacion)
    raise ApiError if @debe_fallar

    @calificaciones << calificacion
    Calificacion.new(descripcion: @descripcion_calificacion, puntaje: calificacion.puntaje)
  end

  def obtener_sugerencias(_email)
    return nil if @debe_fallar

    MapeadorSugerenciasApi.desde_json(@sugerencias_mock)
  end

  def obtener_novedades
    raise ApiError if @debe_fallar

    @novedades_mock
  end

  def agregar_a_lista(contenido)
    raise ApiError if @debe_fallar

    @agregados_a_lista << contenido
    return @resultado_lista_mock if @resultado_lista_mock

    ResultadoLista.new(
      contenido: ContenidoLista.new(titulo: contenido.titulo, tipo: 'pelicula'),
      cantidad: @agregados_a_lista.size,
      agregado: true
    )
  end

  def obtener_lista(_email)
    raise ApiError if @debe_fallar

    @lista_mock
  end

  def eliminar_de_lista(contenido)
    raise ApiError if @debe_fallar

    @eliminados_de_lista << contenido
    eliminado = ContenidoLista.new(titulo: contenido.titulo, tipo: 'pelicula')
    ResultadoLista.new(contenido: eliminado, cantidad: @lista_mock.cantidad, agregado: false)
  end

  def obtener_likes(_email)
    raise ApiError if @debe_fallar

    @likes_mock
  end
end
