class PresentadorRegistro
  def self.render(resultado)
    case resultado.estado
    when :bienvenida then bienvenida
    when :pedir_email then pedir_email(resultado.nombre)
    when :usuario_creado then usuario_creado(resultado.nombre, resultado.email)
    when :email_invalido then email_invalido
    end
  end

  def self.bienvenida
    '¡Bienvenido al bot de Netflix! 🍿✨ Vemos que no estás registrado ¿Cuál es tu nombre? 😊'
  end

  def self.pedir_email(nombre)
    "Muy bien, #{nombre}! 🎬 Para finalizar ¿Cuál es tu mail? 📧"
  end

  def self.usuario_creado(nombre, email)
    "#{nombre}, tu usuario asociado al mail #{email} fue creado con exito ¿Que deseas hacer ahora?"
  end

  def self.email_invalido
    '❌ Ese mail no es válido. Intentá de nuevo. 📧'
  end

  def self.usuario_ya_registrado(nombre)
    "¡Ya estás registrado como #{nombre}! 🍿 ¿En qué puedo ayudarte?"
  end
end
