require_relative 'despachador_intenciones'
require_relative 'errores'
require_relative 'gestor_lista'
require_relative 'interpretacion_ia'
require_relative 'novedades'
require_relative 'registrar_usuario'
require_relative 'sesion'
require_relative 'sugeridor'
require_relative '../mensajes'

class GestorConversacion
  def initialize(puerto_ia, puerto_api)
    @puerto_ia = puerto_ia
    @puerto_api = puerto_api
    @registrar_usuario = RegistrarUsuario.new(puerto_api)
    @despachador = DespachadorIntenciones.new(
      sugeridor: Sugeridor.new(puerto_api, puerto_ia),
      novedades: Novedades.new(puerto_api),
      lista: GestorLista.new(puerto_api)
    )
    @sesiones = {}
  end

  def procesar_mensaje(chat_id, username, texto)
    cid = chat_id.to_s
    usuario = @puerto_api.buscar_usuario_por_chat_id(cid)
    sesion = sesion_para(cid, username).marcar_registrado(valor: !usuario.nil?)
    interpretacion = @puerto_ia.interpretar(texto, sesion)
    return Mensajes.mensaje_error if interpretacion.intencion == :error

    if usuario
      @despachador.despachar(interpretacion.intencion, usuario, interpretacion)
    else
      @registrar_usuario.mensaje_para(sesion, cid, interpretacion, texto)
    end
  rescue ApiError
    Mensajes.mensaje_error
  end

  private

  def sesion_para(chat_id, username)
    @sesiones[chat_id] ||= Sesion.new(username: username)
  end
end
