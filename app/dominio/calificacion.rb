class Calificacion
  attr_reader :chat_id, :codigo, :puntaje, :descripcion

  def initialize(puntaje:, chat_id: nil, codigo: nil, descripcion: nil)
    @chat_id = chat_id
    @codigo = codigo
    @puntaje = puntaje
    @descripcion = descripcion
  end
end
