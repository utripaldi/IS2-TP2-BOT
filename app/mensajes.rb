class Mensajes
  SUBTITULOS_CLIMA = {
    'lluvia_hoy' => '☔ Día de lluvia: ideal para quedarse en casa',
    'lluvia_2_dias' => '☂️ Lluvia para hoy y mañana: ideal para una maratón corta',
    'lluvia_3_dias' => '🌊 Varios días de lluvia: hora de una serie larga',
    'despejado' => '🌤️ Día despejado: una peli y a disfrutar el resto del día'
  }.freeze

  ICONOS_CLIMA = { 'serie' => '📺', 'miniserie' => '🎬', 'pelicula' => '🎥' }.freeze
  ENCABEZADO_CLIMA = "Sugerencias para hoy\n____________________________________".freeze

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

  def self.mensaje_calificacion_registrada(titulo, puntaje, tipo: nil, capitulo: nil, temporada: nil)
    detalles = { 'serie' => "el capítulo #{capitulo} de la temporada #{temporada} de #{titulo}",
                 'miniserie' => "el capítulo #{capitulo} de #{titulo}" }
    contenido = detalles.fetch(tipo, titulo)
    "¡Gracias por tu opinion! Calificaste #{contenido} con #{puntaje}"
  end

  def self.mensaje_calificacion_error
    '❌ No pudimos registrar tu calificación.'
  end

  def self.mensaje_sugerencias(sugerencias)
    return mensaje_sugerencias_likes(sugerencias) if sugerencias.nil? || sugerencias.empty?

    primer = sugerencias.first
    es_clima = primer.key?(:clima) || primer.key?('clima')
    es_clima ? mensaje_sugerencias_clima(sugerencias) : mensaje_sugerencias_likes(sugerencias)
  end

  def self.mensaje_sugerencias_likes(sugerencias)
    encabezado = "💡 Sugerencias por likes\n_______________________"
    return "#{encabezado}\n\nPor el momento no tenemos sugerencias disponibles para vos." if sugerencias.nil? || sugerencias.empty?

    lineas = sugerencias.each_with_index.map do |sug, idx|
      "#{icono_posicion(idx + 1)} #{icono_tipo(sug[:tipo])} #{sug[:titulo]} - 👍 #{formatear_numero(sug[:likes].to_i)}"
    end
    "#{encabezado}\n\n#{lineas.join("\n")}"
  end

  def self.mensaje_sugerencias_clima(sugerencias)
    return "☀️ #{ENCABEZADO_CLIMA}\n\nPor el momento no tenemos sugerencias disponibles para vos." if sugerencias.nil? || sugerencias.empty?

    sit = extraer_situacion_clima(sugerencias)
    encabezado = "#{sit == 'despejado' ? '☀️' : '🌧️'} #{ENCABEZADO_CLIMA}"
    subtitulo = SUBTITULOS_CLIMA.fetch(sit, SUBTITULOS_CLIMA['despejado'])
    cuerpo = formatear_cuerpo_clima(sugerencias)
    "#{encabezado}\n\n#{subtitulo}\n\n#{cuerpo}"
  end

  def self.extraer_situacion_clima(sugerencias)
    primer = sugerencias.first
    (primer[:clima] || primer['clima'] || :despejado).to_s
  end

  def self.formatear_cuerpo_clima(sugerencias)
    sugerencias.map do |item|
      tipo = (item[:tipo] || item['tipo']).to_s.downcase
      "#{ICONOS_CLIMA.fetch(tipo, '🎥')} #{item[:titulo] || item['titulo']}"
    end.join("\n")
  end

  def self.mensaje_sugerencias_error
    '❌ Ocurrió un error al obtener las sugerencias. Por favor, intentá nuevamente más tarde.'
  end

  def self.mensaje_novedades(novedades)
    encabezado = "🔔 🆕 Últimas novedades\n_______________________"
    return "#{encabezado}\nPor el momento no tenemos novedades disponibles." if novedades.nil? || novedades.empty?

    lineas = novedades.map { |n| "#{icono_tipo(n[:tipo])} #{n[:titulo]} (#{n[:anio]})" }
    "#{encabezado}\n\n#{lineas.join("\n\n")}"
  end

  def self.mensaje_novedades_error
    '❌ Ocurrió un error al obtener las novedades. Por favor, intentá nuevamente más tarde.'
  end

  def self.icono_posicion(posicion)
    { 1 => '🥇', 2 => '🥈', 3 => '🥉', 4 => '4️⃣', 5 => '5️⃣' }.fetch(posicion, "#{posicion}️⃣")
  end

  def self.icono_tipo(tipo)
    { 'serie' => '📺', 'miniserie' => '🎬' }.fetch(tipo.to_s.downcase, '📽️')
  end

  def self.formatear_numero(numero)
    numero.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1.').reverse
  end
end
