class ListaContenidos
  attr_reader :peliculas, :series, :miniseries

  def initialize(peliculas: [], series: [], miniseries: [])
    @peliculas = peliculas
    @series = series
    @miniseries = miniseries
  end

  def cantidad
    peliculas.size + series.size + miniseries.size
  end

  def vacia?
    cantidad.zero?
  end
end
