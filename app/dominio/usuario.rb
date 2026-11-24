class Usuario
  attr_reader :nombre, :email, :chat_id, :username

  def initialize(nombre:, email:, chat_id:, username: nil)
    @nombre = nombre
    @email = email
    @chat_id = chat_id
    @username = username
  end
end
