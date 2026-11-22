class Mensajes
  def self.mensaje_bienvenida
    '¡Bienvenido al bot de Netflix! 🍿✨ Vemos que no estás registrado ¿Cuál es tu nombre? 😊'
  end

  def self.mensaje_usuario_ya_registrado(nombre)
    "¡Ya estás registrado como #{nombre}! 🍿 ¿En qué puedo ayudarte?"
  end

  def self.mensaje_default_registrado(nombre)
    "¡Hola de nuevo, #{nombre}! 🍿 ¿Qué deseas ver hoy?"
  end

  def self.mensaje_pedir_email(nombre)
    "Muy bien, #{nombre}! 🎬 Para finalizar ¿Cuál es tu mail? 📧"
  end

  def self.mensaje_usuario_creado(nombre, email)
    "#{nombre}, tu usuario asociado al mail #{email} fue creado con exito ¿Que deseas hacer ahora?"
  end

  def self.mensaje_email_invalido
    '❌ Ese mail no es válido. Intentá de nuevo. 📧'
  end

  def self.mensaje_comando_desconocido
    'Uh? No te entiendo! Me repetis la pregunta?'
  end

  def self.mensaje_error_ia
    '¡Ups! Hubo un error, por favor volvé a intentarlo más tarde.'
  end

  def self.mensaje_calificacion_registrada(descripcion, puntaje)
    "¡Gracias por tu opinion! Calificaste #{descripcion} con #{puntaje}"
  end

  def self.mensaje_calificacion_error
    '❌ No pudimos registrar tu calificación.'
  end

  def self.mensaje_sugerencias_error
    '❌ Ocurrió un error al obtener las sugerencias. Por favor, intentá nuevamente más tarde.'
  end

  def self.mensaje_novedades(novedades)
    encabezado = "🔔 🆕 Últimas novedades\n_______________________"
    return "#{encabezado}\nPor el momento no tenemos novedades disponibles." if novedades.nil? || novedades.empty?

    "#{encabezado}\n\n#{novedades.map { |n| "#{icono_tipo(n[:tipo])} #{n[:titulo]} (#{n[:anio]})" }.join("\n\n")}"
  end

  def self.mensaje_novedades_error
    '❌ Ocurrió un error al obtener las novedades. Por favor, intentá nuevamente más tarde.'
  end

  def self.icono_tipo(tipo)
    { 'serie' => '📺', 'miniserie' => '🎬' }.fetch(tipo.to_s.downcase, '📽️')
  end
end
