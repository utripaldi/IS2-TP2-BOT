class InterpretacionIA
  attr_reader :intencion, :datos

  def initialize(intencion, datos = {})
    @intencion = intencion.to_sym
    @datos = datos || {}
  end

  def nombre
    @datos[:nombre]
  end

  def email
    @datos[:email]
  end

  def titulo
    @datos[:titulo]
  end
end
