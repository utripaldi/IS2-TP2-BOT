class SugerenciaDetallada
  attr_reader :titulo, :genero, :anio, :detalles_omdb

  def initialize(titulo:, genero:, anio:, detalles_omdb:)
    @titulo = titulo
    @genero = genero
    @anio = anio
    @detalles_omdb = detalles_omdb
  end

  def director
    @detalles_omdb.director
  end

  def actores
    @detalles_omdb.actores
  end

  def sinopsis
    @detalles_omdb.sinopsis
  end

  def con_sinopsis(nueva_sinopsis)
    detalles = DetallesOmdb.new(
      director: director,
      actores: actores,
      sinopsis: nueva_sinopsis
    )
    self.class.new(
      titulo: titulo,
      genero: genero,
      anio: anio,
      detalles_omdb: detalles
    )
  end
end
