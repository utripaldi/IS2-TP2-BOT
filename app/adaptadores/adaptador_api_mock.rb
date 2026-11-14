require_relative '../puertos/puerto_api'

class AdaptadorApiMock < PuertoApi
  EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i

  attr_accessor :debe_fallar, :titulo_calificacion, :calificacion_duplicada
  attr_reader :calificaciones

  def initialize
    super()
    @usuarios = {}
    @calificaciones = []
    @debe_fallar = false
    @calificacion_duplicada = false
    @titulo_calificacion = 'Inception'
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
    if @calificacion_duplicada
      return { ok: false, error: 'Ya calificaste este contenido',
               titulo: @titulo_calificacion, duplicada: true }
    end
    return { ok: false, error: 'Error simulado' } if @debe_fallar

    @calificaciones << datos_calificacion
    { ok: true, titulo: @titulo_calificacion, puntaje: datos_calificacion[:puntaje] }
  end
end
