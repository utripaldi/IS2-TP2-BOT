class PuertoApi
  def buscar_usuario_por_chat_id(_chat_id)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #buscar_usuario_por_chat_id'
  end

  def registrar_usuario(_usuario)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #registrar_usuario'
  end

  def registrar_calificacion(_calificacion)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #registrar_calificacion'
  end

  def obtener_sugerencias(_email)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #obtener_sugerencias'
  end

  def obtener_novedades
    raise NotImplementedError, 'Los adaptadores de API deben implementar #obtener_novedades'
  end

  def agregar_a_lista(_contenido)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #agregar_a_lista'
  end

  def obtener_lista(_email)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #obtener_lista'
  end

  def eliminar_de_lista(_contenido)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #eliminar_de_lista'
  end

  def obtener_likes(_email)
    raise NotImplementedError, 'Los adaptadores de API deben implementar #obtener_likes'
  end
end
