class PresentadorConversacion
  def self.saludo_registrado(nombre)
    "¡Hola de nuevo, #{nombre}! 🍿 ¿Qué deseas ver hoy?"
  end

  def self.error
    '¡Ups! Hubo un error, por favor volvé a intentarlo más tarde.'
  end

  def self.comando_desconocido
    'Uh? No te entiendo! Me repetis la pregunta?'
  end
end
