require_relative 'calificacion'
require_relative 'contexto_conversacion'
require_relative 'errores'
require_relative 'interpretacion_ia'
require_relative 'gestor_lista'
require_relative 'registrar_usuario'
require_relative '../mensajes'
require_relative '../presentadores/presentador_sugerencias'

class GestorConversacion
  def initialize(puerto_ia, puerto_api)
    @puerto_ia = puerto_ia
    @puerto_api = puerto_api
    @gestor_lista = GestorLista.new(@puerto_api)
    @registrar_usuario = RegistrarUsuario.new(@puerto_api)
    @sesiones = {}
  end

  def procesar_mensaje(chat_id, username, texto)
    cid = chat_id.to_s
    usuario = @puerto_api.buscar_usuario_por_chat_id(cid)
    sesion = sesion_para(cid, username).marcar_registrado(valor: !usuario.nil?)
    interpretacion = @puerto_ia.interpretar(texto, sesion)
    return Mensajes.mensaje_error if interpretacion.intencion == :error

    usuario ? manejar_usuario_registrado(usuario, interpretacion) : manejar_usuario_no_registrado(sesion, cid, interpretacion, texto)
  rescue ApiError
    Mensajes.mensaje_error
  end

  def calificar(chat_id, codigo, puntaje)
    calificacion = @puerto_api.registrar_calificacion(
      Calificacion.new(chat_id: chat_id.to_s, codigo: codigo, puntaje: puntaje.to_i)
    )
    Mensajes.mensaje_calificacion_registrada(calificacion.descripcion, puntaje)
  rescue ApiError
    Mensajes.mensaje_calificacion_error
  end

  private

  def sesion_para(chat_id, username)
    @sesiones[chat_id] ||= ContextoConversacion.new(username: username)
  end

  def manejar_usuario_registrado(usuario, interpretacion)
    case interpretacion.intencion
    when :registrarse, :dar_nombre, :dar_email
      Mensajes.mensaje_usuario_ya_registrado(usuario.nombre)
    when :pedir_sugerencias
      obtener_sugerencias_para(usuario)
    when :pedir_novedades
      obtener_novedades
    when :agregar_a_lista
      @gestor_lista.agregar(usuario, interpretacion.titulo)
    when :ver_lista
      @gestor_lista.ver(usuario)
    else
      Mensajes.mensaje_default_registrado(usuario.nombre)
    end
  end

  def obtener_sugerencias_para(usuario)
    sugerencia = @puerto_api.obtener_sugerencias(usuario.email)
    return Mensajes.mensaje_sugerencias_error if sugerencia.nil?

    sugerencia = traducir_sinopsis(sugerencia)
    PresentadorSugerencias.render(sugerencia)
  end

  def traducir_sinopsis(sugerencia)
    return sugerencia unless sugerencia.is_a?(SugerenciaDetallada)

    traducida = @puerto_ia.traducir_al_espanol(sugerencia.sinopsis)
    return sugerencia if traducida.nil? || traducida.strip.empty?

    sugerencia.con_sinopsis(traducida)
  end

  def obtener_novedades
    resultado = @puerto_api.obtener_novedades
    return Mensajes.mensaje_novedades_error unless resultado[:ok]

    Mensajes.mensaje_novedades(resultado[:novedades])
  end

  def manejar_usuario_no_registrado(sesion, chat_id, interpretacion, texto)
    @registrar_usuario.mensaje_para(sesion, chat_id, interpretacion, texto)
  end
end
