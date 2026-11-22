class DetallesOmdb
  attr_reader :director, :actores, :sinopsis

  def initialize(director:, actores:, sinopsis:)
    @director = director
    @actores = actores
    @sinopsis = sinopsis
  end
end
