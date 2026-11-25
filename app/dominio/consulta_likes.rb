class ConsultaLikes
  def initialize(puerto_api)
    @puerto_api = puerto_api
  end

  def para(usuario)
    @puerto_api.obtener_likes(usuario.email)
  end
end
