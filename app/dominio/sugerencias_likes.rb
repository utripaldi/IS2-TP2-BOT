class SugerenciasLikes
  class Item
    attr_reader :titulo, :tipo, :likes

    def initialize(titulo:, tipo:, likes:)
      @titulo = titulo
      @tipo = tipo
      @likes = likes.to_i
    end
  end

  attr_reader :items

  def initialize(items: [])
    @items = items
  end
end
