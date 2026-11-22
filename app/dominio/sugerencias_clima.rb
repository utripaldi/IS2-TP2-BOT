class SugerenciasClima
  class Item
    attr_reader :titulo, :tipo

    def initialize(titulo:, tipo:)
      @titulo = titulo
      @tipo = tipo
    end
  end

  attr_reader :clima, :items

  def initialize(clima:, items: [])
    @clima = clima.to_s
    @items = items
  end
end
