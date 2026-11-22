require 'spec_helper'
require_relative '../../app/dominio/sugerencias_clima'
require_relative '../../app/dominio/sugerencias_likes'
require_relative '../../app/dominio/sugerencias_vacias'

describe 'Modelos de dominio de sugerencias' do
  describe SugerenciasClima do
    let(:item) { SugerenciasClima::Item.new(titulo: 'Chernobyl', tipo: 'miniserie') }
    let(:sug) { described_class.new(clima: 'lluvia_hoy', items: [item]) }

    it 'encapsula el clima y sus items' do
      expect(sug.clima).to eq('lluvia_hoy')
      expect(sug.items.size).to eq(1)
      expect(sug.items.first.titulo).to eq('Chernobyl')
    end
  end

  describe SugerenciasLikes do
    let(:item) { SugerenciasLikes::Item.new(titulo: 'Inception', tipo: 'pelicula', likes: 100) }
    let(:sug) { described_class.new(items: [item]) }

    it 'encapsula los items rankeados por likes' do
      expect(sug.items.size).to eq(1)
      expect(sug.items.first.titulo).to eq('Inception')
      expect(sug.items.first.likes).to eq(100)
    end
  end

  describe SugerenciasVacias do
    it 'indica que esta vacia' do
      expect(described_class.new).to be_empty
    end
  end
end
