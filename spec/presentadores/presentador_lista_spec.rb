require 'spec_helper'
require_relative '../../app/dominio/contenido_lista'
require_relative '../../app/dominio/errores'
require_relative '../../app/dominio/lista_contenidos'
require_relative '../../app/dominio/resultado_lista'
require_relative '../../app/presentadores/presentador_lista'

describe PresentadorLista do
  def resultado(agregado: true, cantidad: 1)
    contenido = ContenidoLista.new(titulo: 'Inception', tipo: 'pelicula')
    ResultadoLista.new(contenido: contenido, cantidad: cantidad, agregado: agregado)
  end

  def lista_con_contenidos
    ListaContenidos.new(
      peliculas: [ContenidoLista.new(titulo: 'Inception', genero: 'Sci-Fi', anio: 2010)],
      series: [ContenidoLista.new(titulo: 'Dark', genero: 'Misterio', anio: 2017)]
    )
  end

  it 'renderiza mensaje cuando se agrega exitosamente un contenido' do
    esperado = "✅ ¡Agregado a tu lista!\n_______________________\n\n🎥 Inception\n\n" \
               "📋 Tenés 1 de 20 contenidos guardados.\n\n🍿 ¡Ya lo tenés a mano para verlo más adelante!"
    expect(described_class.render_agregar(resultado)).to eq(esperado)
  end

  it 'renderiza mensaje cuando el contenido ya estaba en la lista' do
    esperado = "ℹ️ Ya lo tenés en tu lista\n_______________________\n\n🎥 Inception ya estaba guardada, " \
               "así que no la agregué de nuevo.\n\n📋 Tenés 5 de 20 contenidos guardados."
    expect(described_class.render_agregar(resultado(agregado: false, cantidad: 5))).to eq(esperado)
  end

  it 'renderiza error de titulo requerido o lista llena' do
    expect(described_class.render_error_agregar(TituloRequeridoError.new)).to include('Indicame el título')
    expect(described_class.render_error_agregar(ListaLlenaError.new)).to include('🚫 Tu lista está llena')
  end

  it 'renderiza error de contenido inexistente o fallo de api' do
    expect(described_class.render_error_agregar(ContenidoInexistenteError.new)).to include('🔍 No encontré ese título')
    expect(described_class.render_error_agregar(ApiError.new)).to eq('❌ No pudimos agregar el contenido a tu lista.')
  end

  it 'renderiza una lista vacia' do
    lista = ListaContenidos.new
    expect(described_class.render(lista)).to eq(
      "📋 Mi lista\n_______________________\n\n📭 Todavía no guardaste ningún contenido.\n\n" \
      '💡 Agregá películas, series o miniseries para armar tu lista.'
    )
  end

  it 'renderiza los contenidos agrupados por seccion' do
    salida = described_class.render(lista_con_contenidos)
    expect(salida).to include('🎥 Películas', '📺 Series', '📂 Tenés 2 de 20 contenidos guardados.')
  end

  it 'renderiza error al obtener la lista' do
    expect(described_class.error_al_obtener).to eq('❌ No pudimos obtener tu lista.')
  end

  it 'renderiza mensaje cuando se elimina exitosamente un contenido' do
    esperado = "🗑️ ¡Eliminado de tu lista!\n_______________________\n\n🎥 Inception\n\n" \
               "📋 Tenés 0 de 20 contenidos guardados.\n\n✨ Tu lista queda actualizada."
    expect(described_class.render_eliminar(resultado(agregado: false, cantidad: 0))).to eq(esperado)
  end

  it 'renderiza los errores al eliminar un contenido' do
    expect(described_class.render_error_eliminar(ContenidoNoEnListaError.new)).to include('🔍 No está en tu lista', 'no hay nada para eliminar')
    expect(described_class.render_error_eliminar(ApiError.new)).to eq('❌ No pudimos eliminar el contenido de tu lista.')
  end
end
