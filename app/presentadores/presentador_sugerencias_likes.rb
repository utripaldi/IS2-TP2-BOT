class PresentadorSugerenciasLikes
  ICONOS = { 1 => '🥇', 2 => '🥈', 3 => '🥉' }.freeze
  ICONOS_TIPO = { 'serie' => '📺', 'miniserie' => '🎬', 'pelicula' => '📽️' }.freeze

  def self.render(sugerencias_likes)
    lineas = sugerencias_likes.items.each_with_index.map do |item, idx|
      pos = icono_posicion(idx + 1)
      tipo = ICONOS_TIPO.fetch(item.tipo.to_s.downcase, '📽️')
      "#{pos} #{tipo} #{item.titulo} - 👍 #{formatear_numero(item.likes)}"
    end
    "💡 Sugerencias por likes\n_______________________\n\n#{lineas.join("\n")}"
  end

  def self.icono_posicion(pos)
    ICONOS.fetch(pos, "#{pos}️⃣")
  end

  def self.formatear_numero(numero)
    numero.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1.').reverse
  end
end
