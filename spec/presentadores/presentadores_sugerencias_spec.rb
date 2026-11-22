require 'spec_helper'
require_relative '../../app/presentadores/presentador_sugerencias'

describe 'Presentadores de sugerencias' do
  describe PresentadorSugerenciasClima do
    let(:item_peli) { SugerenciasClima::Item.new(titulo: 'Inception', tipo: 'pelicula') }
    let(:item_serie) { SugerenciasClima::Item.new(titulo: 'Chernobyl', tipo: 'miniserie') }

    it 'formatea con icono de sol para día despejado' do
      sug = SugerenciasClima.new(clima: 'despejado', items: [item_peli])
      expect(described_class.render(sug)).to include('☀️ Sugerencias para hoy', '🎥 Inception')
    end

    it 'formatea con icono de lluvia para día lluvioso' do
      sug = SugerenciasClima.new(clima: 'lluvia_hoy', items: [item_serie])
      expect(described_class.render(sug)).to include('🌧️ Sugerencias para hoy', '🎬 Chernobyl')
    end
  end

  describe PresentadorSugerenciasLikes do
    let(:item_serie) { SugerenciasLikes::Item.new(titulo: 'Chernobyl', tipo: 'miniserie', likes: 1250) }
    let(:item_peli) { SugerenciasLikes::Item.new(titulo: 'Inception', tipo: 'pelicula', likes: 2) }
    let(:sug) { SugerenciasLikes.new(items: [item_serie, item_peli]) }

    it 'formatea el ranking de likes con medallas' do
      texto = described_class.render(sug)
      expect(texto).to include('💡 Sugerencias por likes', '🥇 🎬 Chernobyl - 👍 1.250')
    end
  end

  describe PresentadorSugerencias do
    it 'despacha a sugerencias vacias' do
      expect(described_class.render(SugerenciasVacias.new)).to eq(
        '🍿😕 Por el momento no tenemos sugerencias disponibles para vos.'
      )
    end
  end
end
