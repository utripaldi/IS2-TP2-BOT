require_relative '../puertos/puerto_api'
require_relative './mapeador_sugerencias_api'

class AdaptadorApiMock < PuertoApi
  EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i

  attr_accessor :debe_fallar, :descripcion_calificacion, :sugerencias_mock,
                :novedades_mock, :resultado_lista_mock, :lista_mock
  attr_reader :calificaciones, :agregados_a_lista

  def initialize
    super()
    @usuarios = {}
    @calificaciones = []
    @agregados_a_lista = []
    @debe_fallar = false
    @resultado_lista_mock = nil
    @lista_mock = { peliculas: [], series: [], miniseries: [] }
    @descripcion_calificacion = 'Inception'
    @sugerencias_mock = [
      { codigo: 'MS1', titulo: 'Chernobyl', tipo: 'miniserie', likes: 1250 },
      { codigo: 'P1', titulo: 'Inception', tipo: 'pelicula', likes: 2 }
    ]
    @novedades_mock = [
      { codigo: 'P2', titulo: 'Titanic', tipo: 'pelicula', anio: 1997 },
      { codigo: 'MS2', titulo: 'The Queen\'s Gambit', tipo: 'miniserie', anio: 2020 }
    ]
  end

  def buscar_usuario_por_chat_id(chat_id)
    @usuarios[chat_id.to_s]
  end

  def registrar_usuario(datos_usuario)
    return { ok: false, error: 'Error simulado' } if @debe_fallar

    chat_id = (datos_usuario[:chat_id] || datos_usuario[:telegram_chat_id]).to_s
    email = datos_usuario[:email]
    return { ok: false, error: 'Email inválido' } unless email =~ EMAIL_REGEX

    usuario = {
      id: @usuarios.size + 1,
      nombre: datos_usuario[:nombre],
      email: email,
      chat_id: chat_id,
      username: datos_usuario[:username] || datos_usuario[:telegram_username]
    }
    @usuarios[chat_id] = usuario
    { ok: true, usuario: usuario }
  end

  def registrar_calificacion(datos_calificacion)
    return { ok: false, error: 'Error simulado' } if @debe_fallar

    @calificaciones << datos_calificacion
    { ok: true, descripcion: @descripcion_calificacion,
      puntaje: datos_calificacion[:puntaje] }
  end

  def obtener_sugerencias(_email)
    return nil if @debe_fallar

    MapeadorSugerenciasApi.desde_json(@sugerencias_mock)
  end

  def obtener_novedades
    return { ok: false, error: 'Error simulado' } if @debe_fallar

    { ok: true, novedades: @novedades_mock }
  end

  def agregar_a_lista(datos_contenido)
    return { ok: false, error: 'Error simulado' } if @debe_fallar

    @agregados_a_lista << datos_contenido.dup
    return @resultado_lista_mock if @resultado_lista_mock

    { ok: true, contenido: { titulo: datos_contenido[:titulo], tipo: 'pelicula' },
      cantidad: @agregados_a_lista.size, agregado: true }
  end

  def obtener_lista(_email)
    return { ok: false, error: 'Error simulado' } if @debe_fallar

    { ok: true, lista: @lista_mock }
  end
end
