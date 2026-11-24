class Usuario
  attr_reader :id, :nombre, :email, :chat_id, :username

  def initialize(id: nil, nombre: nil, email: nil, chat_id: nil, username: nil)
    @id = id
    @nombre = nombre
    @email = email
    @chat_id = chat_id
    @username = username
  end
end
