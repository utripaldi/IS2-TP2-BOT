class PresentadorSugerenciaDetallada
  def self.render(sugerencia)
    [
      "🎲 Sugerencia detallada\n────────────────────────",
      "📽 #{sugerencia.titulo}\n📅 Año: #{sugerencia.anio}\n🎭 Género: #{sugerencia.genero}",
      "📝 Sinopsis\n#{sugerencia.sinopsis}",
      "👤 Director\n#{sugerencia.director}",
      "🎭 Actores\n#{sugerencia.actores}"
    ].join("\n\n")
  end
end
