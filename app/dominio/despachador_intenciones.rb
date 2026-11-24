require_relative '../mensajes'

class DespachadorIntenciones
  def initialize(sugeridor:, novedades:, lista:)
    @handlers = handlers(sugeridor, novedades, lista)
  end

  def despachar(intencion, usuario, interpretacion)
    manejador = @handlers[intencion]
    return Mensajes.mensaje_default_registrado(usuario.nombre) unless manejador

    manejador.call(usuario, interpretacion)
  end

  private

  def handlers(sugeridor, novedades, lista)
    {
      registrarse: method(:usuario_ya_registrado),
      dar_nombre: method(:usuario_ya_registrado),
      dar_email: method(:usuario_ya_registrado),
      pedir_sugerencias: ->(usuario, _interpretacion) { sugeridor.para(usuario) },
      pedir_novedades: ->(_usuario, _interpretacion) { novedades.para },
      agregar_a_lista: ->(usuario, interpretacion) { lista.agregar(usuario, interpretacion.titulo) },
      ver_lista: ->(usuario, _interpretacion) { lista.ver(usuario) }
    }
  end

  def usuario_ya_registrado(usuario, _interpretacion)
    Mensajes.mensaje_usuario_ya_registrado(usuario.nombre)
  end
end
