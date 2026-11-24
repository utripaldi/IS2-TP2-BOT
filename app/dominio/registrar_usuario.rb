require_relative '../mensajes'

class RegistrarUsuario
  def initialize(puerto_api)
    @puerto_api = puerto_api
  end

  def mensaje_para(sesion, chat_id, interpretacion, texto)
    sesion.completar_nombre(interpretacion.nombre, texto)
    sesion.completar_email(interpretacion.email, texto)

    sesion.datos_completos? ? registrar(sesion, chat_id) : pedir_dato_faltante(sesion)
  end

  private

  def registrar(sesion, chat_id)
    usuario = Usuario.new(email: sesion.email, nombre: sesion.nombre,
                          chat_id: chat_id, username: sesion.username)
    resultado = @puerto_api.registrar_usuario(usuario)

    return Mensajes.mensaje_usuario_creado(sesion.nombre, sesion.email) if resultado

    sesion.descartar_email
    Mensajes.mensaje_email_invalido
  end

  def pedir_dato_faltante(sesion)
    case sesion.solicitar_dato_faltante
    when :nombre then Mensajes.mensaje_bienvenida
    else Mensajes.mensaje_pedir_email(sesion.nombre)
    end
  end
end
