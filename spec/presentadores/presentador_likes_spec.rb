require 'spec_helper'
require_relative '../../app/dominio/contenido_lista'
require_relative '../../app/dominio/lista_contenidos'
require_relative '../../app/presentadores/presentador_likes'

describe PresentadorLikes do
  def likes_con_contenidos
    ListaContenidos.new(
      peliculas: [ContenidoLista.new(titulo: 'Inception', genero: 'Sci-Fi', anio: 2010)],
      series: [ContenidoLista.new(titulo: 'Dark', genero: 'Misterio', anio: 2017)]
    )
  end

  def mensaje_con_likes
    "👍 Mis likes\n_______________________\n\n" \
      "🎥 Películas\n• Inception · Sci-Fi · 2010\n\n" \
      "📺 Series\n• Dark · Misterio · 2017\n\n" \
      "👍 Le diste like a 2 contenidos.\n\n" \
      '📣 ¡Recomendá tus favoritos a quien quieras!'
  end

  def mensaje_sin_likes
    "👍 Mis likes\n_______________________\n\n" \
      "📭 Todavía no le diste like a ningún contenido.\n\n" \
      '💡 Cuando algo te guste, dale like y lo vas a encontrar acá.'
  end

  it 'renderiza los likes agrupados por tipo' do
    expect(described_class.render(likes_con_contenidos)).to eq(mensaje_con_likes)
  end

  it 'renderiza un mensaje cuando no hay likes' do
    expect(described_class.render(ListaContenidos.new)).to eq(mensaje_sin_likes)
  end

  it 'renderiza el error al obtener los likes' do
    expect(described_class.error_al_obtener).to eq('❌ No pudimos obtener tus likes.')
  end
end
