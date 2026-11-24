require_relative 'resultado_registro'
require_relative 'usuario'

class RegistrarUsuario
  def initialize(puerto_api)
    @puerto_api = puerto_api
  end

  def procesar(sesion, chat_id, interpretacion, texto)
    sesion.completar_nombre(interpretacion.nombre, texto)
    sesion.completar_email(interpretacion.email, texto)

    return registrar(sesion, chat_id) if sesion.datos_completos?

    pedir_dato_faltante(sesion)
  end

  private

  def registrar(sesion, chat_id)
    usuario = Usuario.new(email: sesion.email, nombre: sesion.nombre,
                          chat_id: chat_id, username: sesion.username)
    resultado = @puerto_api.registrar_usuario(usuario)

    return ResultadoRegistro.new(estado: :usuario_creado, nombre: sesion.nombre, email: sesion.email) if resultado

    sesion.descartar_email
    ResultadoRegistro.new(estado: :email_invalido)
  end

  def pedir_dato_faltante(sesion)
    case sesion.solicitar_dato_faltante
    when :nombre then ResultadoRegistro.new(estado: :bienvenida)
    else ResultadoRegistro.new(estado: :pedir_email, nombre: sesion.nombre)
    end
  end
end
