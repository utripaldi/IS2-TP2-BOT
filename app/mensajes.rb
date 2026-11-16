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

  def self.mensaje_calificacion_registrada(titulo, puntaje, tipo: nil, capitulo: nil,
                                           temporada: nil)
    contenido = case tipo
                when 'serie'
                  "el capítulo #{capitulo} de la temporada #{temporada} de #{titulo}"
                when 'miniserie'
                  "el capítulo #{capitulo} de #{titulo}"
                else
                  titulo
                end
    "¡Gracias por tu opinion! Calificaste #{contenido} con #{puntaje}"
  end

  def self.mensaje_calificacion_error
    '❌ No pudimos registrar tu calificación.'
  end

  def self.mensaje_sugerencias_likes(sugerencias)
    encabezado = "💡 Sugerencias por likes\n_______________________"
    vacio = sugerencias.nil? || sugerencias.empty?
    return "#{encabezado}\nPor el momento no tenemos sugerencias disponibles para vos." if vacio

    lineas = sugerencias.each_with_index.map do |sug, idx|
      icono_pos = icono_posicion(idx + 1)
      icono_t = icono_tipo(sug[:tipo])
      likes = formatear_numero(sug[:likes].to_i)
      "#{icono_pos} #{icono_t} #{sug[:titulo]} - 👍 #{likes}"
    end
    "#{encabezado}\n#{lineas.join("\n")}"
  end

  def self.mensaje_sugerencias_error
    '❌ Ocurrió un error al obtener las sugerencias. Por favor, intentá nuevamente más tarde.'
  end

  def self.mensaje_novedades(novedades)
    encabezado = "🔔 🆕 Últimas novedades\n_______________________"
    vacio = novedades.nil? || novedades.empty?
    return "#{encabezado}\nPor el momento no tenemos novedades disponibles." if vacio

    lineas = novedades.map do |novedad|
      icono = icono_tipo(novedad[:tipo])
      "#{icono} #{novedad[:titulo]} (#{novedad[:anio]})"
    end

    "#{encabezado}\n\n#{lineas.join("\n\n")}"
  end

  def self.mensaje_novedades_error
    '❌ Ocurrió un error al obtener las novedades. Por favor, intentá nuevamente más tarde.'
  end

  def self.icono_posicion(posicion)
    iconos = { 1 => '🥇', 2 => '🥈', 3 => '🥉', 4 => '4️⃣', 5 => '5️⃣' }
    iconos[posicion] || "#{posicion}️⃣"
  end

  def self.icono_tipo(tipo)
    case tipo.to_s.downcase
    when 'serie' then '📺'
    when 'miniserie' then '🎬'
    else '📽️'
    end
  end

  def self.formatear_numero(numero)
    numero.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1.').reverse
  end
end
