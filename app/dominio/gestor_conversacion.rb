require_relative 'contexto_conversacion'
require_relative 'interpretacion_ia'
require_relative 'gestor_lista'
require_relative '../mensajes'
require_relative '../presentadores/presentador_sugerencias'

class GestorConversacion
  REGEX_EMAIL = /\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z]{2,}\b/i

  attr_reader :puerto_ia, :puerto_api

  def initialize(puerto_ia, puerto_api)
    @puerto_ia = puerto_ia.is_a?(PuertoIA) ? puerto_ia : puerto_api
    @puerto_api = puerto_api.is_a?(PuertoApi) ? puerto_api : puerto_ia
    @gestor_lista = GestorLista.new(@puerto_api)
    @sesiones = {}
  end

  def procesar_mensaje(chat_id, username, texto)
    cid = chat_id.to_s
    usuario = @puerto_api.buscar_usuario_por_chat_id(cid)
    sesion = sesion_para(cid, username)
    contexto = ContextoConversacion.new(estado: sesion[:estado], nombre: sesion[:nombre], registrado: !usuario.nil?)
    interpretacion = @puerto_ia.interpretar(texto, contexto)
    return Mensajes.mensaje_error_ia if interpretacion.intencion == :error

    usuario ? manejar_usuario_registrado(usuario, interpretacion) : manejar_usuario_no_registrado(sesion, cid, interpretacion, texto)
  end

  def calificar(chat_id, codigo, puntaje)
    resultado = @puerto_api.registrar_calificacion(
      chat_id: chat_id.to_s,
      codigo: codigo,
      puntaje: puntaje.to_i
    )
    return Mensajes.mensaje_calificacion_error unless resultado[:ok]

    Mensajes.mensaje_calificacion_registrada(resultado[:descripcion], puntaje)
  end

  private

  def sesion_para(chat_id, username)
    @sesiones[chat_id] ||= { estado: :inicio, nombre: nil, email: nil, username: username }
  end

  def manejar_usuario_registrado(usuario, interpretacion)
    case interpretacion.intencion
    when :registrarse, :dar_nombre, :dar_email
      Mensajes.mensaje_usuario_ya_registrado(usuario[:nombre])
    when :pedir_sugerencias
      obtener_sugerencias_para(usuario)
    when :pedir_novedades
      obtener_novedades
    when :agregar_a_lista
      @gestor_lista.agregar(usuario, interpretacion.titulo)
    when :ver_lista
      @gestor_lista.ver(usuario)
    else
      Mensajes.mensaje_default_registrado(usuario[:nombre])
    end
  end

  def obtener_sugerencias_para(usuario)
    sugerencia = @puerto_api.obtener_sugerencias(usuario[:email])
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
    actualizar_datos_sesion(sesion, interpretacion, texto)
    return registrar_en_api_y_responder(sesion, chat_id) if sesion[:nombre] && sesion[:email]

    if sesion[:nombre].nil?
      sesion[:estado] = :esperando_nombre
      Mensajes.mensaje_bienvenida
    else
      sesion[:estado] = :esperando_email
      Mensajes.mensaje_pedir_email(sesion[:nombre])
    end
  end

  def actualizar_datos_sesion(sesion, interpretacion, texto)
    extraer_nombre(sesion, interpretacion, texto)
    extraer_email(sesion, interpretacion, texto)
  end

  def extraer_nombre(sesion, interpretacion, texto)
    return if sesion[:nombre]

    nombre = interpretacion.nombre || (texto if sesion[:estado] == :esperando_nombre)
    sesion[:nombre] = nombre.to_s.strip if nombre
  end

  def extraer_email(sesion, interpretacion, texto)
    return if sesion[:email]

    email = interpretacion.email || texto.to_s[REGEX_EMAIL]
    sesion[:email] = email if email
  end

  def registrar_en_api_y_responder(sesion, chat_id)
    nombre = sesion[:nombre]
    email = sesion[:email]
    resultado = @puerto_api.registrar_usuario(
      email: email, nombre: nombre,
      chat_id: chat_id, username: sesion[:username]
    )
    return Mensajes.mensaje_usuario_creado(nombre, email) if resultado[:ok]

    sesion[:email] = nil
    Mensajes.mensaje_email_invalido
  end
end
